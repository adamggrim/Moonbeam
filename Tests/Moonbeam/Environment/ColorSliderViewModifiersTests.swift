import Testing
@testable import Moonbeam
import SwiftUI

@Suite struct ColorSliderViewModifiersTests {
    @Test("Thumb style resolves to colorOutline for hard-edge sliders and standard for continuous sliders")
    func thumbStyleDefaultResolution() {
        #expect(ColorSliderThumbStyle.resolved(nil, discreteColorCount: 0) == .standard)
        #expect(ColorSliderThumbStyle.resolved(nil, discreteColorCount: 6) == .colorOutline())
    }

    @Test("Explicit thumb style overrides default resolution")
    func explicitThumbStyleOverridesDefault() {
        #expect(ColorSliderThumbStyle.resolved(.standard, discreteColorCount: 6) == .standard)
        #expect(
            ColorSliderThumbStyle.resolved(.colorOutline(lineWidth: 3.0, padding: 6.0), discreteColorCount: 0)
                == .colorOutline(lineWidth: 3.0, padding: 6.0)
        )
    }

    @Test("DefaultColorSliderStyle.Stroke uses default line width when omitted")
    func strokeDefaultLineWidth() {
        let defaultStroke = DefaultColorSliderStyle.Stroke(.white)
        let customStroke = DefaultColorSliderStyle.Stroke(.secondary, lineWidth: 2.5)

        #expect(defaultStroke.lineWidth == ColorSliderDefaults.strokeLineWidth)
        #expect(customStroke.lineWidth == 2.5)
    }

    @Test("Tap-to-seek defaults to true for hard-edge sliders and false for continuous sliders")
    func allowsTapToSeekDefaultResolution() {
        #expect(ColorSlider<ColorSpectrum, ColorSliderPreview>.resolvedAllowsTapToSeek(nil, discreteColorCount: 0) == false)
        #expect(ColorSlider<HardEdgeColors, ColorSliderPreview>.resolvedAllowsTapToSeek(nil, discreteColorCount: 6) == true)
    }

    @Test("Explicit tap-to-seek overrides default resolution")
    func explicitAllowsTapToSeekOverridesDefault() {
        #expect(ColorSlider<ColorSpectrum, ColorSliderPreview>.resolvedAllowsTapToSeek(true, discreteColorCount: 0) == true)
        #expect(ColorSlider<HardEdgeColors, ColorSliderPreview>.resolvedAllowsTapToSeek(false, discreteColorCount: 6) == false)
    }

    @Test("Thumb visibility environment defaults to automatic")
    func thumbVisibilityDefault() {
        #expect(EnvironmentValues().colorSliderThumbVisibility == .automatic)
    }

    @Test("Track scrubbing defaults to true when thumb is hidden and false otherwise")
    func allowsTrackScrubbingDefaultResolution() {
        #expect(
            ColorSlider<ColorSpectrum, ColorSliderPreview>
                .resolvedAllowsTrackScrubbing(nil, thumbVisibility: .automatic) == false
        )
        #expect(
            ColorSlider<ColorSpectrum, ColorSliderPreview>
                .resolvedAllowsTrackScrubbing(nil, thumbVisibility: .visible) == false
        )
        #expect(
            ColorSlider<ColorSpectrum, ColorSliderPreview>
                .resolvedAllowsTrackScrubbing(nil, thumbVisibility: .hidden) == true
        )
        #expect(
            ColorSlider<ColorSpectrum, ColorSliderPreview>
                .resolvedAllowsTrackScrubbing(true, thumbVisibility: .automatic) == true
        )
        #expect(
            ColorSlider<ColorSpectrum, ColorSliderPreview>
                .resolvedAllowsTrackScrubbing(false, thumbVisibility: .hidden) == false
        )
    }

    @Test("Preview visibility environment defaults to automatic")
    func previewVisibilityDefault() {
        #expect(EnvironmentValues().colorSliderPreviewVisibility == .automatic)
    }

    @Test("Accessibility position visibility environment defaults to automatic")
    func accessibilityPositionVisibilityDefault() {
        #expect(EnvironmentValues().colorSliderAccessibilityPositionVisibility == .automatic)
    }

    @Test("Thumb drag scale and preview hidden scale environment values use ColorSliderDefaults")
    func scaleEnvironmentDefaults() {
        let environment = EnvironmentValues()
        #expect(environment.colorSliderThumbDragScale == ColorSliderDefaults.thumbDragScale)
        #expect(environment.colorSliderPreviewHiddenScale == ColorSliderDefaults.previewHiddenScale)
    }

    @Test("Interaction and accessibility environment values expose expected defaults")
    func interactionAndAccessibilityEnvironmentDefaults() {
        let environment = EnvironmentValues()
        #expect(environment.colorSliderDragMinimumDistance == 0.0)
        #expect(environment.colorSliderAccessibilityStep == ColorSliderDefaults.accessibilityStep)
        #expect(environment.colorSliderAccessibilityValueFormatter == nil)
    }
}
