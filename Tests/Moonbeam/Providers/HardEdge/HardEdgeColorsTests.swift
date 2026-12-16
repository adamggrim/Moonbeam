import Testing
@testable import Moonbeam
import SwiftUI

@Suite struct HardEdgeColorsTests {
    @Test("Hard-edge modifier validates bounds")
    func boundsValidation() {
        let gradient = ColorGradient(colors: [.black, .white])

        let edgeZero = gradient.hardEdge(steps: 0)
        let edgeOne = gradient.hardEdge(steps: 1)

        #expect(edgeZero.colors.isEmpty)
        #expect(edgeOne.colors.isEmpty)
    }

    @Test("Hard-edge modifier converts array")
    func modifierConversion() {
        let gradient = ColorGradient(colors: [.black, .white])
        let hardEdgeProvider = gradient.hardEdge(steps: 4)

        #expect(hardEdgeProvider.colors.count == 4)

        guard case .discrete(let sourceColors) = hardEdgeProvider.track else {
            Issue.record("Expected converted color track to be discrete.")
            return
        }

        #expect(sourceColors.count == 4)
    }

    @Test("Hard-edge modifier preserves existing color arrays")
    func arrayBypass() {
        let initialColors: [Color] = [.red, .blue, .green]
        let originalProvider = HardEdgeColors(colors: initialColors)

        let modifiedProvider = originalProvider.hardEdge(steps: 10)

        // Return the original array when the source was already hard-edge.
        #expect(modifiedProvider.colors.count == 3)
    }

    @Test("Hard-edge modifier resolves dynamic colors using the provided EnvironmentValues")
    func dynamicColorEnvironmentResolution() {
        let gradient = ColorGradient(colors: [.primary, .primary], colorSpace: .oklch)

        var lightEnvironment = EnvironmentValues()
        lightEnvironment.colorScheme = .light

        var darkEnvironment = EnvironmentValues()
        darkEnvironment.colorScheme = .dark

        let lightHardEdge = gradient.hardEdge(steps: 4, in: lightEnvironment)
        let darkHardEdge = gradient.hardEdge(steps: 4, in: darkEnvironment)

        let lightLab = ColorSpaceConverter.colorToOklab(lightHardEdge.colors[0], in: lightEnvironment)
        let darkLab = ColorSpaceConverter.colorToOklab(darkHardEdge.colors[0], in: darkEnvironment)

        #expect(lightHardEdge.colors.count == 4)
        #expect(darkHardEdge.colors.count == 4)
        #expect(lightLab.L < 0.2)
        #expect(darkLab.L > 0.8)
    }

    @Test("Implicit hard-edge spectrum preserves sampled accessibility color names")
    func implicitHardEdgePreservesAccessibilityNames() {
        let spectrum = ColorSpectrum.hsb(
            startHue: 0.0,
            endHue: 0.5,
            saturation: 0.6,
            brightness: 0.6
        )
        let hardEdge = spectrum.hardEdge(steps: 6)

        #expect(hardEdge.accessibilityColorName(at: 0.5 / 6.0) == ColorSpectrum.AccessibilityStrings.default.red)
        #expect(hardEdge.accessibilityColorName(at: 1.5 / 6.0) == ColorSpectrum.AccessibilityStrings.default.orange)
        #expect(hardEdge.accessibilityColorName(at: 2.5 / 6.0) == ColorSpectrum.AccessibilityStrings.default.yellow)

        let bypassed = hardEdge.hardEdge(steps: 12)
        #expect(bypassed.accessibilityColorName(at: 1.5 / 6.0) == ColorSpectrum.AccessibilityStrings.default.orange)

        #expect(hardEdge.accessibilityColorName(at: -0.5) == hardEdge.accessibilityColorName(at: 0.0))
        #expect(hardEdge.accessibilityColorName(at: 1.5) == hardEdge.accessibilityColorName(at: 1.0))
    }

    @Test("Explicit HardEdgeColors reports nil accessibility color names")
    func explicitHardEdgeReturnsNilAccessibilityName() {
        let explicit = HardEdgeColors(colors: [.green, .yellow, .orange, .red, .purple, .blue])
        #expect(explicit.accessibilityColorName(at: 1.5 / 6.0) == nil)
    }

    @Test("Discrete VoiceOver formatting announces 1-based positions and respects overrides")
    func discreteVoiceOverFormatting() {
        let implicitSpectrum = ColorSpectrum.hsb(
            startHue: 0.0,
            endHue: 0.5,
            saturation: 0.6,
            brightness: 0.6
        ).hardEdge(steps: 6)
        let explicit = HardEdgeColors(colors: [.green, .yellow, .orange, .red, .purple, .blue])

        let secondStop = 1.5 / 6.0

        let implicitValue = ColorSlider<HardEdgeColors, ColorSliderPreview>.formattedAccessibilityValue(
            value: secondStop,
            colorName: implicitSpectrum.accessibilityColorName(at: secondStop),
            discreteColorCount: 6,
            positionVisibility: .automatic,
            formatter: nil
        )
        #expect(implicitValue == "orange, 2 of 6")

        let explicitValue = ColorSlider<HardEdgeColors, ColorSliderPreview>.formattedAccessibilityValue(
            value: secondStop,
            colorName: explicit.accessibilityColorName(at: secondStop),
            discreteColorCount: 6,
            positionVisibility: .visible,
            formatter: nil
        )
        #expect(explicitValue == "2 of 6")

        let boundaryEndValue = ColorSlider<HardEdgeColors, ColorSliderPreview>.formattedAccessibilityValue(
            value: 1.0,
            colorName: nil,
            discreteColorCount: 6,
            positionVisibility: .automatic,
            formatter: nil
        )
        #expect(boundaryEndValue == "6 of 6")

        let hiddenImplicit = ColorSlider<HardEdgeColors, ColorSliderPreview>.formattedAccessibilityValue(
            value: secondStop,
            colorName: implicitSpectrum.accessibilityColorName(at: secondStop),
            discreteColorCount: 6,
            positionVisibility: .hidden,
            formatter: nil
        )
        #expect(hiddenImplicit == "orange")

        let hiddenExplicit = ColorSlider<HardEdgeColors, ColorSliderPreview>.formattedAccessibilityValue(
            value: secondStop,
            colorName: nil,
            discreteColorCount: 6,
            positionVisibility: .hidden,
            formatter: nil
        )
        #expect(hiddenExplicit == "")

        let customFormatted = ColorSlider<HardEdgeColors, ColorSliderPreview>.formattedAccessibilityValue(
            value: secondStop,
            colorName: implicitSpectrum.accessibilityColorName(at: secondStop),
            discreteColorCount: 6,
            positionVisibility: .automatic,
            formatter: { value, name in "\(name ?? "unknown") @ \(Int((value * 100).rounded()))" }
        )
        #expect(customFormatted == "orange @ 25")

        let continuousValue = ColorSlider<ColorSpectrum, ColorSliderPreview>.formattedAccessibilityValue(
            value: 0.5,
            colorName: nil,
            discreteColorCount: 0,
            positionVisibility: .automatic,
            formatter: nil
        )
        #expect(continuousValue == 0.5.formatted(.percent))
    }

    @Test("HardEdgeColors Equatable compares colors and sampled accessibility names")
    func hardEdgeEquatable() {
        let explicit = HardEdgeColors(colors: [.red, .green, .blue])
        let identicalExplicit = HardEdgeColors(colors: [.red, .green, .blue])
        let reorderedExplicit = HardEdgeColors(colors: [.blue, .green, .red])

        #expect(explicit == identicalExplicit)
        #expect(explicit != reorderedExplicit)

        let implicit = ColorSpectrum.hsb(startHue: 0.0, endHue: 0.5).hardEdge(steps: 4)
        let identicalImplicit = ColorSpectrum.hsb(startHue: 0.0, endHue: 0.5).hardEdge(steps: 4)
        let differentSteps = ColorSpectrum.hsb(startHue: 0.0, endHue: 0.5).hardEdge(steps: 6)
        let explicitWithSameColors = HardEdgeColors(colors: implicit.colors)

        #expect(implicit == identicalImplicit)
        #expect(implicit != differentSteps)
        #expect(implicit != explicitWithSameColors)
    }

    @Test("HardEdgeColors maps NaN and negative infinity to first stop and positive infinity to last stop")
    func nonFinitePositionClamping() {
        let hardEdge = ColorSpectrum.hsb(startHue: 0.0, endHue: 0.5).hardEdge(steps: 4)

        #expect(hardEdge.color(at: .nan) == hardEdge.colors.first)
        #expect(hardEdge.color(at: -.infinity) == hardEdge.colors.first)
        #expect(hardEdge.color(at: .infinity) == hardEdge.colors.last)

        #expect(hardEdge.accessibilityColorName(at: .nan) == hardEdge.accessibilityColorName(at: 0.0))
        #expect(hardEdge.accessibilityColorName(at: -.infinity) == hardEdge.accessibilityColorName(at: 0.0))
        #expect(hardEdge.accessibilityColorName(at: .infinity) == hardEdge.accessibilityColorName(at: 1.0))
    }
}
