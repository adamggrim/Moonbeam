import Testing
@testable import Moonbeam
import SwiftUI

@Suite struct SpectrumGeneratorTests {
    @Test("Resolve a monochrome start section")
    func monochromeStartSection() {
        let startSections: [ColorSpectrum.MonochromeSection] = [.black(fraction: 0.999)]
        let configuration = SpectrumConfiguration(
            colorSpace: .hsb,
            gamut: .sRGB,
            startSections: startSections,
            endSections: [],
            startHue: 0.0,
            endHue: 1.0,
            primaryValue: 1.0,
            secondaryValue: 1.0,
            primaryBends: [],
            secondaryBends: []
        )
        let color = SpectrumGenerator.color(
            at: 0.0,
            configuration: configuration
        )
        #expect(color == Color(hue: 0.0, saturation: 1.0, brightness: 0.0))
    }

    @Test("Resolve the middle of a spectrum slider without bends")
    func middleOfSpectrum() {
        let configuration = SpectrumConfiguration(
            colorSpace: .hsb,
            gamut: .sRGB,
            startSections: [],
            endSections: [],
            startHue: 0.0,
            endHue: 1.0,
            primaryValue: 1.0,
            secondaryValue: 1.0,
            primaryBends: [],
            secondaryBends: []
        )
        let color = SpectrumGenerator.color(
            at: 0.5,
            configuration: configuration
        )
        #expect(color == Color(hue: 0.5, saturation: 1.0, brightness: 1.0))
    }

    @Test("Apply the correct bend target to primary values")
    func appliedSpectrumBend() {
        let bends: [ColorSpectrum.BendSection] = [.oneWay(startHue: 0.0, endHue: 0.5, target: 0.2)]
        let configuration = SpectrumConfiguration(
            colorSpace: .hsb,
            gamut: .sRGB,
            startSections: [],
            endSections: [],
            startHue: 0.0,
            endHue: 1.0,
            primaryValue: 1.0,
            secondaryValue: 1.0,
            primaryBends: bends,
            secondaryBends: []
        )
        let color = SpectrumGenerator.color(
            at: 0.25,
            configuration: configuration
        )
        #expect(color == Color(hue: 0.25, saturation: 0.7, brightness: 1.0))
    }

    @Test("HSB spectrum defaults to Display P3 wide-gamut colors")
    func hsbDisplayP3Output() {
        let spectrum = ColorSpectrum.hsb
        let red = spectrum.color(at: 0.0)
        let resolved = red.resolve(in: EnvironmentValues())

        #expect(spectrum.gamut == .displayP3)
        #expect(red == Color(.displayP3, red: 1.0, green: 0.0, blue: 0.0))
        #expect(resolved.red > 1.0)
    }

    @Test(
        "Oklch spectrum preserves Display P3 gamut and clamps in sRGB",
        arguments: [0.08, 0.4, 0.5]
    )
    func oklchDisplayP3VsSRGB(position: Double) {
        let p3Spectrum = ColorSpectrum.oklch(lightness: 0.5, chroma: 0.3, startHue: 0.0, endHue: 1.0)
        let sRGBSpectrum = ColorSpectrum.oklch(
            lightness: 0.5,
            chroma: 0.3,
            startHue: 0.0,
            endHue: 1.0,
            gamut: .sRGB
        )

        let p3Color = p3Spectrum.color(at: position)
        let sRGBColor = sRGBSpectrum.color(at: position)
        let environment = EnvironmentValues()

        let p3Resolved = p3Color.resolve(in: environment)
        let sRGBResolved = sRGBColor.resolve(in: environment)
        let p3Lab = ColorSpaceConverter.colorToOklab(p3Color, in: environment)
        let sRGBLab = ColorSpaceConverter.colorToOklab(sRGBColor, in: environment)

        #expect(p3Spectrum.gamut == .displayP3)
        #expect(sRGBSpectrum.gamut == .sRGB)
        #expect([p3Resolved.red, p3Resolved.green, p3Resolved.blue].contains { $0 < 0.0 || $0 > 1.0 })
        #expect([sRGBResolved.red, sRGBResolved.green, sRGBResolved.blue].allSatisfy { (0.0...1.0).contains($0) })
        #expect(hypot(p3Lab.a, p3Lab.b) > hypot(sRGBLab.a, sRGBLab.b))
    }

    @Test("Reversed spectrum applies leading one-way bend ease-out from startHue")
    func reversedSpectrumLeadingOneWayBend() throws {
        let bends: [ColorSpectrum.BendSection] = [.oneWay(startHue: 0.5, endHue: 0.9, target: 0.2)]
        let configuration = SpectrumConfiguration(
            colorSpace: .hsb,
            gamut: .displayP3,
            startSections: [],
            endSections: [],
            startHue: 0.9,
            endHue: 0.1,
            primaryValue: 1.0,
            secondaryValue: 1.0,
            primaryBends: bends,
            secondaryBends: []
        )

        let startComponents = try #require(
            SpectrumGenerator.components(at: 0.0, configuration: configuration)
        )
        let midBendComponents = try #require(
            SpectrumGenerator.components(at: 0.25, configuration: configuration)
        )
        let endBendComponents = try #require(
            SpectrumGenerator.components(at: 0.5, configuration: configuration)
        )

        #expect(abs(startComponents.hue - 0.9) < 0.0001)
        #expect(abs(startComponents.primary - 0.2) < 0.0001)

        #expect(abs(midBendComponents.hue - 0.7) < 0.0001)
        #expect(abs(midBendComponents.primary - 0.7) < 0.0001)

        #expect(abs(endBendComponents.hue - 0.5) < 0.0001)
        #expect(abs(endBendComponents.primary - 1.0) < 0.0001)
    }

    @Test("Reversed spectrum applies trailing one-way bend ease-in toward endHue")
    func reversedSpectrumTrailingOneWayBend() throws {
        let bends: [ColorSpectrum.BendSection] = [.oneWay(startHue: 0.5, endHue: 0.1, target: 0.2)]
        let configuration = SpectrumConfiguration(
            colorSpace: .hsb,
            gamut: .displayP3,
            startSections: [],
            endSections: [],
            startHue: 0.9,
            endHue: 0.1,
            primaryValue: 1.0,
            secondaryValue: 1.0,
            primaryBends: bends,
            secondaryBends: []
        )

        let entryComponents = try #require(
            SpectrumGenerator.components(at: 0.5, configuration: configuration)
        )
        let midBendComponents = try #require(
            SpectrumGenerator.components(at: 0.75, configuration: configuration)
        )
        let endComponents = try #require(
            SpectrumGenerator.components(at: 1.0, configuration: configuration)
        )

        #expect(abs(entryComponents.hue - 0.5) < 0.0001)
        #expect(abs(entryComponents.primary - 1.0) < 0.0001)

        #expect(abs(midBendComponents.hue - 0.3) < 0.0001)
        #expect(abs(midBendComponents.primary - 0.7) < 0.0001)

        #expect(abs(endComponents.hue - 0.1) < 0.0001)
        #expect(abs(endComponents.primary - 0.2) < 0.0001)
    }

    @Test("ColorSpectrum Equatable compares HSB and Oklch configuration properties")
    func spectrumEquatable() {
        func makeHSB(
            startSections: [ColorSpectrum.MonochromeSection] = [.black(fraction: 0.1)],
            endSections: [ColorSpectrum.MonochromeSection] = [.white(fraction: 0.1)],
            startHue: Double = 0.0,
            gamut: ColorSliderGamut = .displayP3,
            accessibilityStrings: ColorSpectrum.AccessibilityStrings = .default,
            saturationBend: ColorSpectrum.BendSection = .oneWay(startHue: 0.0, endHue: 0.2, target: 0.5)
        ) -> ColorSpectrum {
            ColorSpectrum.hsb(
                startSections: startSections,
                endSections: endSections,
                startHue: startHue,
                saturation: 0.85,
                brightness: 0.9,
                gamut: gamut,
                accessibilityStrings: accessibilityStrings,
                saturationBends: [saturationBend],
                brightnessBends: [.twoWay(startHue: 0.3, endHue: 0.6, target: 0.4)]
            )
        }

        var customStrings = ColorSpectrum.AccessibilityStrings()
        customStrings.red = "crimson"

        let baselineHSB = makeHSB()
        #expect(baselineHSB == makeHSB())
        #expect(baselineHSB != makeHSB(startSections: [.white(fraction: 0.1)]))
        #expect(baselineHSB != makeHSB(endSections: [.white(fraction: 0.2)]))
        #expect(baselineHSB != makeHSB(startHue: 0.1))
        #expect(baselineHSB != makeHSB(gamut: .sRGB))
        #expect(baselineHSB != makeHSB(accessibilityStrings: customStrings))
        #expect(baselineHSB != makeHSB(saturationBend: .twoWay(startHue: 0.0, endHue: 0.2, target: 0.5)))

        let makeOklch = { (chroma: Double) in
            ColorSpectrum.oklch(
                lightness: 0.7,
                chroma: chroma,
                lightnessBends: [.oneWay(startHue: 0.0, endHue: 0.2, target: 0.85)]
            )
        }
        #expect(makeOklch(0.2) == makeOklch(0.2))
        #expect(makeOklch(0.2) != makeOklch(0.25))

        #expect(ColorSpectrum.hsb == ColorSpectrum.hsb())
        #expect(ColorSpectrum.oklch == ColorSpectrum.oklch())
        #expect(ColorSpectrum.hsb != ColorSpectrum.oklch)
        #expect(
            ColorSpectrum.hsb(saturation: 0.15, brightness: 0.75)
            != ColorSpectrum.oklch(lightness: 0.75, chroma: 0.15)
        )
    }

    @Test("Spectrum maps NaN and negative infinity to start and positive infinity to end")
    func nonFinitePositionClamping() {
        let spectrum = ColorSpectrum.hsb(
            startSections: [.black(fraction: 0.2)],
            endSections: [.white(fraction: 0.2)],
            gamut: .sRGB
        )

        #expect(spectrum.color(at: .nan) == spectrum.color(at: 0.0))
        #expect(spectrum.color(at: -.infinity) == spectrum.color(at: 0.0))
        #expect(spectrum.color(at: .infinity) == spectrum.color(at: 1.0))
    }
}
