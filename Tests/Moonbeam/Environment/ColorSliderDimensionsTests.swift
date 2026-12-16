import Testing
@testable import Moonbeam
import SwiftUI

@Suite struct ColorSliderDimensionsTests {
    @Test("Dimension resolution falls back to default control size metrics")
    func fallbackToControlSize() {
        let dimensions = ColorSliderDimensions()
        let expectedThickness = ColorSliderDefaults.trackThickness(for: .regular)
        let resolvedThickness = dimensions.resolvedTrackThickness(for: .regular)
        #expect(resolvedThickness == expectedThickness)
        let resolvedThumbLength = dimensions.resolvedThumbLength(for: .regular)
        #expect(resolvedThumbLength == expectedThickness * 2.0)
    }

    @Test("Explicit dimensions successfully override control size fallbacks")
    func explicitDimensions() {
        let dimensions = ColorSliderDimensions(thickness: 10.0, thumbLength: 30.0)
        let resolvedThickness = dimensions.resolvedTrackThickness(for: .regular)
        #expect(resolvedThickness == 10.0)
        let resolvedThumbLength = dimensions.resolvedThumbLength(for: .regular)
        #expect(resolvedThumbLength == 30.0)
    }

    @Test("Color outline thumb length resolves from track thickness, padding and stroke width")
    func colorOutlineThumbLength() {
        let dimensions = ColorSliderDimensions(thickness: 20.0, thumbLength: 50.0)
        let resolvedThumbLength = dimensions.resolvedThumbLength(
            for: .regular,
            thumbStyle: .colorOutline(lineWidth: 3.0, padding: 4.0)
        )
        #expect(resolvedThumbLength == 31.0)
    }

    @Test("Cross-axis length accounts for stroke overhang and clamps to track thickness")
    func resolvedCrossAxisLength() {
        let standard = ColorSliderDimensions(thickness: 30.0, thumbLength: 20.0)
        #expect(standard.resolvedCrossAxisLength(for: .regular, thumbStyle: .standard) == 30.0)

        let outline = ColorSliderDimensions(thickness: 20.0)
        #expect(
            outline.resolvedCrossAxisLength(
                for: .regular,
                thumbStyle: .colorOutline(lineWidth: 3.0, padding: 4.0)
            ) == 34.0
        )
        #expect(
            outline.resolvedCrossAxisLength(
                for: .regular,
                thumbStyle: .standard,
                thumbVisibility: .hidden
            ) == 20.0
        )
        #expect(
            outline.resolvedCrossAxisLength(
                for: .regular,
                thumbStyle: .colorOutline(lineWidth: 3.0, padding: 4.0),
                thumbVisibility: .hidden
            ) == 20.0
        )
    }

    @Test("Merging dimensions overrides non-nil values and preserves ancestor settings")
    func mergePreservesAncestorValues() {
        var dimensions = ColorSliderDimensions(
            length: 200.0,
            thickness: 24.0,
            thumbLength: 40.0,
            previewSize: 60.0
        )

        dimensions.merge(thickness: 32.0, cornerRadius: 8.0)

        #expect(dimensions.length == 200.0)
        #expect(dimensions.thickness == 32.0)
        #expect(dimensions.cornerRadius == 8.0)
        #expect(dimensions.thumbLength == 40.0)
        #expect(dimensions.previewSize == 60.0)
    }

    @Test("Negative and non-finite explicit dimensions clamp to zero")
    func negativeAndNonFiniteDimensionsClampToZero() {
        let negative = ColorSliderDimensions(
            length: -100.0,
            thickness: -12.0,
            cornerRadius: -4.0,
            thumbThickness: -8.0,
            thumbLength: -20.0,
            previewSize: -40.0
        )

        #expect(negative.sanitizedLength == 0.0)
        #expect(negative.sanitizedCornerRadius == 0.0)
        #expect(negative.sanitizedThumbThickness == 0.0)
        #expect(negative.resolvedTrackThickness(for: .regular) == 0.0)
        #expect(negative.resolvedThumbLength(for: .regular) == 0.0)
        #expect(negative.resolvedCrossAxisLength(for: .regular) == 0.0)
        #expect(negative.resolvedPreviewSize(for: .regular) == 0.0)

        let nonFinite = ColorSliderDimensions(
            length: .nan,
            thickness: .infinity,
            cornerRadius: -.infinity,
            thumbThickness: .nan,
            thumbLength: .infinity,
            previewSize: .nan
        )

        #expect(nonFinite.sanitizedLength == 0.0)
        #expect(nonFinite.sanitizedCornerRadius == 0.0)
        #expect(nonFinite.sanitizedThumbThickness == 0.0)
        #expect(nonFinite.resolvedTrackThickness(for: .regular) == 0.0)
        #expect(nonFinite.resolvedThumbLength(for: .regular) == 0.0)
        #expect(nonFinite.resolvedCrossAxisLength(for: .regular) == 0.0)
        #expect(nonFinite.resolvedPreviewSize(for: .regular) == 0.0)

        let validTrack = ColorSliderDimensions(thickness: 20.0)
        #expect(
            validTrack.resolvedThumbLength(
                for: .regular,
                thumbStyle: .colorOutline(lineWidth: -3.0, padding: .nan)
            ) == 20.0
        )
        #expect(
            validTrack.resolvedCrossAxisLength(
                for: .regular,
                thumbStyle: .colorOutline(lineWidth: .infinity, padding: -4.0)
            ) == 20.0
        )
    }
}
