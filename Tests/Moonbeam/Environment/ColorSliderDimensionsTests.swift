import Testing
@testable import Moonbeam
import SwiftUI

@Suite struct ColorSliderDimensionsTests {
    @Test("Dimension resolution falls back to default control size metrics")
    func fallbackToControlSize() {
        let dimensions = ColorSliderDimensions()
        let resolvedThickness = dimensions.resolvedTrackThickness(for: .regular)
        #expect(resolvedThickness == 24.0)
        let resolvedThumbLength = dimensions.resolvedThumbLength(for: .regular)
        #expect(resolvedThumbLength == 48.0)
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
    }

    @Test("Merging dimensions overrides non-nil values and preserves ancestor settings")
    func mergePreservesAncestorValues() {
        var dimensions = ColorSliderDimensions(
            length: 200.0,
            thickness: 24.0,
            previewSize: 60.0,
            previewHiddenScale: 0.5,
            thumbDragScale: 1.25
        )

        dimensions.merge(thickness: 32.0, cornerRadius: 8.0)

        #expect(dimensions.length == 200.0)
        #expect(dimensions.thickness == 32.0)
        #expect(dimensions.cornerRadius == 8.0)
        #expect(dimensions.previewSize == 60.0)
        #expect(dimensions.previewHiddenScale == 0.5)
        #expect(dimensions.thumbDragScale == 1.25)
    }
}
