import Testing
@testable import Moonbeam
import SwiftUI

@Suite struct SpectrumGeneratorTests {
    @Test("Resolve a monochrome start section")
    func monochromeStartSection() {
        let startSections = [BlackSection(fraction: 0.999)]
        let configuration = SpectrumConfiguration(
            colorSpace: .hsb,
            gamut: .sRGB,
            startSections: startSections,
            endSections: [],
            startHue: 0.0,
            endHue: 1.0,
            primaryValue: 1.0,
            secondaryValue: 1.0,
            primaryBends: nil,
            secondaryBends: nil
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
            primaryBends: nil,
            secondaryBends: nil
        )
        let color = SpectrumGenerator.color(
            at: 0.5,
            configuration: configuration
        )
        #expect(color == Color(hue: 0.5, saturation: 1.0, brightness: 1.0))
    }

    @Test("Apply the correct bend target to primary values")
    func appliedSpectrumBend() {
        let bends = [OneWayBend(startHue: 0.0, endHue: 0.5, target: 0.2)]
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
            secondaryBends: nil
        )
        let color = SpectrumGenerator.color(
            at: 0.25,
            configuration: configuration
        )
        #expect(color == Color(hue: 0.25, saturation: 0.7, brightness: 1.0))
    }

    @Test("HSB spectrum defaults to Display P3 wide-gamut colors")
    func hsbDisplayP3Output() {
        let spectrum = Spectrum<HSB>()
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
        let p3Spectrum = Spectrum<Oklch>(lightness: 0.5, chroma: 0.3, startHue: 0.0, endHue: 1.0)
        let sRGBSpectrum = Spectrum<Oklch>(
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

    @Test("Reversed spectrum applies leading OneWayBend ease-out from startHue")
    func reversedSpectrumLeadingOneWayBend() throws {
        let bends = [OneWayBend(startHue: 0.5, endHue: 0.9, target: 0.2)]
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
            secondaryBends: nil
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

    @Test("Reversed spectrum applies trailing OneWayBend ease-in toward endHue")
    func reversedSpectrumTrailingOneWayBend() throws {
        let bends = [OneWayBend(startHue: 0.5, endHue: 0.1, target: 0.2)]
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
            secondaryBends: nil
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

    @Test("Spectrum Equatable compares HSB and Oklch configuration properties")
    func spectrumEquatable() {
        func makeHSB(
            startSections: [MonochromeSection] = [BlackSection(fraction: 0.1)],
            endSections: [MonochromeSection] = [WhiteSection(fraction: 0.1)],
            startHue: Double = 0.0,
            gamut: ColorGamut = .displayP3,
            accessibilityStrings: SpectrumAccessibilityStrings = .shared,
            saturationBend: BendSection = OneWayBend(startHue: 0.0, endHue: 0.2, target: 0.5)
        ) -> Spectrum<HSB> {
            Spectrum<HSB>(
                startSections: startSections,
                endSections: endSections,
                startHue: startHue,
                saturation: 0.85,
                brightness: 0.9,
                gamut: gamut,
                accessibilityStrings: accessibilityStrings,
                saturationBends: { saturationBend },
                brightnessBends: { TwoWayBend(startHue: 0.3, endHue: 0.6, target: 0.4) }
            )
        }

        var customStrings = SpectrumAccessibilityStrings()
        customStrings.red = "crimson"

        let baselineHSB = makeHSB()
        #expect(baselineHSB == makeHSB())
        #expect(baselineHSB != makeHSB(startSections: [WhiteSection(fraction: 0.1)]))
        #expect(baselineHSB != makeHSB(endSections: [WhiteSection(fraction: 0.2)]))
        #expect(baselineHSB != makeHSB(startHue: 0.1))
        #expect(baselineHSB != makeHSB(gamut: .sRGB))
        #expect(baselineHSB != makeHSB(accessibilityStrings: customStrings))
        #expect(baselineHSB != makeHSB(saturationBend: TwoWayBend(startHue: 0.0, endHue: 0.2, target: 0.5)))

        let makeOklch = { (chroma: Double) in
            Spectrum<Oklch>(
                lightness: 0.7,
                chroma: chroma,
                lightnessBends: { OneWayBend(startHue: 0.0, endHue: 0.2, target: 0.85) }
            )
        }
        #expect(makeOklch(0.2) == makeOklch(0.2))
        #expect(makeOklch(0.2) != makeOklch(0.25))
    }
}
