import Testing
@testable import Moonbeam
import SwiftUI

@Suite struct DefaultColorSliderStyleTests {
    @Test("Automatic style provides expected shadow and Liquid Glass defaults")
    func automaticDefaults() {
        let style = DefaultColorSliderStyle.automatic

        #expect(style.trackShape == nil)
        #expect(style.trackStroke == nil)
        #expect(style.trackShadow == nil)
        #expect(style.thumbShape == nil)
        #expect(style.thumbStroke == nil)
        #expect(style.thumbShadow == ShapeShadow())
        #expect(style.liquidGlassThumb == .dragging)
        #expect(style.previewShape == nil)
        #expect(style.previewStroke == nil)
        #expect(style.previewShadow == ShapeShadow())
    }

    @Test("Fluent builders configure shapes, strokes, shadows, fill and Liquid Glass")
    func fluentBuilders() {
        let customShadow = ShapeShadow(color: .black, radius: 8, x: 1, y: 2)

        let style = DefaultColorSliderStyle.automatic
            .trackShape(Rectangle())
            .trackStroke(.white, lineWidth: 2.0)
            .trackShadow(customShadow)
            .thumbShape(Circle())
            .thumbFill(.ultraThinMaterial)
            .thumbStroke(.primary, lineWidth: 3.0)
            .thumbShadow(nil)
            .liquidGlassThumb(.disabled)
            .previewShape(Capsule())
            .previewStroke(.secondary)
            .previewShadow(nil)

        #expect(style.trackShape != nil)
        #expect(style.trackStroke?.lineWidth == 2.0)
        #expect(style.trackShadow == customShadow)
        #expect(style.thumbShape != nil)
        #expect(style.thumbStroke?.lineWidth == 3.0)
        #expect(style.thumbShadow == nil)
        #expect(style.liquidGlassThumb == .disabled)
        #expect(style.previewShape != nil)
        #expect(style.previewStroke?.lineWidth == ColorSliderDefaults.strokeLineWidth)
        #expect(style.previewShadow == nil)
    }
}
