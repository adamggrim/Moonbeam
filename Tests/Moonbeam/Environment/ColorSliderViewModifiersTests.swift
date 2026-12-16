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

    @MainActor
    @Test("Consolidated modifiers override non-nil parameters while preserving inherited ancestor values")
    func consolidatedModifiersPreserveInheritedValues() throws {
        @MainActor final class EnvironmentBox {
            var values: EnvironmentValues?
        }

        struct EnvironmentCaptureView: View {
            @Environment(\.self) private var environment
            let onCapture: @MainActor (EnvironmentValues) -> Void

            var body: some View {
                let _ = onCapture(environment)
                Rectangle().frame(width: 2.0, height: 2.0)
            }
        }

        let box = EnvironmentBox()
        let view = EnvironmentCaptureView { box.values = $0 }
            // Child overrides (nil parameters must preserve ancestor values).
            .colorSliderTrack(thickness: 28.0)
            .colorSliderThumb(length: 44.0)
            .colorSliderSegments(cornerRadius: 8.0)
            .colorSliderPreview(size: 80.0)
            .colorSliderInteraction(allowsTapToSeek: false)
            .colorSliderAccessibility(step: 0.2)
            // Ancestor configuration.
            .colorSliderTrack(length: 240.0, thickness: 20.0, cornerRadius: 6.0)
            .colorSliderThumb(
                .visible,
                style: .colorOutline(lineWidth: 3.0, padding: 5.0),
                thickness: 18.0,
                length: 36.0,
                dragScale: 1.25
            )
            .colorSliderSegments(spacing: 4.0, cornerRadius: 3.0)
            .colorSliderPreview(.visible, at: .bottom, spacing: 20.0, size: 64.0, hiddenScale: 0.4)
            .colorSliderInteraction(
                snapsToColor: true,
                allowsRubberBanding: true,
                allowsTapToSeek: true,
                allowsTrackScrubbing: false,
                minimumDragDistance: 8.0
            )
            .colorSliderAccessibility(
                step: 0.1,
                positionVisibility: .hidden,
                valueFormatter: { value, name in
                    "\(name ?? "none"):\(Int((value * 100).rounded()))"
                }
            )

        _ = try renderSRGB(of: view, isOpaque: true)
        let resolved = try #require(box.values)

        #expect(resolved.colorSliderDimensions.length == 240.0)
        #expect(resolved.colorSliderDimensions.thickness == 28.0)
        #expect(resolved.colorSliderDimensions.cornerRadius == 6.0)
        #expect(resolved.colorSliderDimensions.thumbThickness == 18.0)
        #expect(resolved.colorSliderDimensions.thumbLength == 44.0)
        #expect(resolved.colorSliderDimensions.segmentSpacing == 4.0)
        #expect(resolved.colorSliderDimensions.segmentCornerRadius == 8.0)
        #expect(resolved.colorSliderDimensions.previewSize == 80.0)

        #expect(resolved.colorSliderThumbVisibility == .visible)
        #expect(resolved.colorSliderThumbStyle == .colorOutline(lineWidth: 3.0, padding: 5.0))
        #expect(resolved.colorSliderThumbDragScale == 1.25)

        #expect(resolved.colorSliderPreviewVisibility == .visible)
        #expect(resolved.colorSliderPreviewPosition == .bottom)
        #expect(resolved.colorSliderPreviewSpacing == 20.0)
        #expect(resolved.colorSliderPreviewHiddenScale == 0.4)

        #expect(resolved.colorSliderSnapsToColor == true)
        #expect(resolved.colorSliderAllowsRubberBanding == true)
        #expect(resolved.colorSliderAllowsTapToSeek == false)
        #expect(resolved.colorSliderAllowsTrackScrubbing == false)
        #expect(resolved.colorSliderDragMinimumDistance == 8.0)

        #expect(resolved.colorSliderAccessibilityStep == 0.2)
        #expect(resolved.colorSliderAccessibilityPositionVisibility == .hidden)
        #expect(resolved.colorSliderAccessibilityValueFormatter?(0.5, "red") == "red:50")
    }
}
