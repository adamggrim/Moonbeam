import CoreGraphics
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

        @MainActor
        @Test("ColorSlider omits preview when hidden and populates it otherwise")
        func colorSliderPreviewResolution() {
            let binding = Binding.constant(0.5)
            let dimensions = ColorSliderDimensions(length: 100.0)

            let defaultSlider = ColorSlider(value: binding)
            #expect(defaultSlider.resolvedPreview(currentColor: .red, dimensions: dimensions) != nil)

            let customSlider = ColorSlider(value: binding) {
                Circle().fill(Color.blue)
            }
            #expect(customSlider.resolvedPreview(currentColor: .red, dimensions: dimensions) != nil)

            let nilPreviewSlider = ColorSlider(value: binding, preview: nil)
            #expect(nilPreviewSlider.resolvedPreview(currentColor: .red, dimensions: dimensions) == nil)

            let explicitEmptySlider = ColorSlider(value: binding, preview: EmptyView())
            #expect(explicitEmptySlider.resolvedPreview(currentColor: .red, dimensions: dimensions) == nil)

            let builderEmptySlider = ColorSlider(value: binding) {
                EmptyView()
            }
            #expect(builderEmptySlider.resolvedPreview(currentColor: .red, dimensions: dimensions) == nil)
        }

        @MainActor
        @Test("DefaultColorSliderStyle skips preview stroke and shadow when preview is nil")
        func defaultStyleOmitsEmptyPreviewWrappers() throws {
            let style = DefaultColorSliderStyle.automatic
                .thumbFill(.clear)
                .thumbShadow(nil)
                .liquidGlassThumb(.disabled)
                .previewStroke(.red, lineWidth: 6.0)
                .previewShadow(ShapeShadow(color: .red, radius: 6.0))

            let configuration = ColorSliderStyleConfiguration(
                value: 0.5,
                color: .red,
                isDragging: true,
                axis: .horizontal,
                layoutDirection: .leftToRight,
                thumbStyle: .standard,
                thumbOffset: .zero,
                thumbMainAxisOffset: 40.0,
                thumbMainAxisBounds: 0.0...80.0,
                thumbSize: CGSize(width: 20.0, height: 20.0),
                rubberBanding: false,
                previewOffset: .zero,
                previewScaleAnchor: .center,
                colorCount: 0,
                track: ColorSliderStyleConfiguration.Track(
                    Color.clear.frame(width: 100.0, height: 20.0)
                ),
                thumb: ColorSliderStyleConfiguration.Thumb(
                    Color.clear.frame(width: 20.0, height: 20.0)
                ),
                preview: nil
            )

            let renderer = ImageRenderer(
                content: style.makeBody(configuration: configuration)
                    .frame(width: 120.0, height: 60.0)
            )
            renderer.scale = 1.0
            renderer.isOpaque = false

            let cgImage = try #require(renderer.cgImage)
            let bytesPerRow = cgImage.width * 4
            var rawBytes = [UInt8](repeating: 0, count: bytesPerRow * cgImage.height)
            let colorSpace = try #require(CGColorSpace(name: CGColorSpace.sRGB))
            let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue
                | CGBitmapInfo.byteOrder32Big.rawValue

            let drew = rawBytes.withUnsafeMutableBytes { buffer -> Bool in
                guard let baseAddress = buffer.baseAddress,
                      let context = CGContext(
                          data: baseAddress,
                          width: cgImage.width,
                          height: cgImage.height,
                          bitsPerComponent: 8,
                          bytesPerRow: bytesPerRow,
                          space: colorSpace,
                          bitmapInfo: bitmapInfo
                      )
                else {
                    return false
                }
                context.draw(cgImage, in: CGRect(x: 0, y: 0, width: cgImage.width, height: cgImage.height))
                return true
            }

            try #require(drew)
            #expect(rawBytes.allSatisfy { $0 == 0 })
        }
    }
