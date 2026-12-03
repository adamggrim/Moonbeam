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
        @Test("ColorSlider omits preview when hidden and passes currentColor to custom preview builders")
        func colorSliderPreviewResolution() {
            @MainActor
            final class PreviewColorRecorder {
                var receivedColors: [Color] = []

                func makePreview(for color: Color) -> some View {
                    receivedColors.append(color)
                    return Rectangle().fill(color)
                }

                func makeEmpty(for color: Color) -> EmptyView {
                    receivedColors.append(color)
                    return EmptyView()
                }
            }

            let binding = Binding.constant(0.5)
            let dimensions = ColorSliderDimensions(length: 100.0)

            let defaultSlider = ColorSlider(value: binding)
            #expect(defaultSlider.resolvedPreview(currentColor: .red, dimensions: dimensions) != nil)

            let convenienceRecorder = PreviewColorRecorder()
            let customSlider = ColorSlider(value: binding) { color in
                convenienceRecorder.makePreview(for: color)
            }
            #expect(convenienceRecorder.receivedColors.isEmpty)
            #expect(customSlider.resolvedPreview(currentColor: .red, dimensions: dimensions) != nil)
            #expect(convenienceRecorder.receivedColors == [.red])
            #expect(customSlider.resolvedPreview(currentColor: .blue, dimensions: dimensions) != nil)
            #expect(convenienceRecorder.receivedColors == [.red, .blue])

            let providerRecorder = PreviewColorRecorder()
            let providerSlider = ColorSlider(
                value: binding,
                colorProvider: ColorGradient(colors: [.orange, .purple])
            ) { color in
                providerRecorder.makePreview(for: color)
            }
            #expect(providerRecorder.receivedColors.isEmpty)
            #expect(providerSlider.resolvedPreview(currentColor: .green, dimensions: dimensions) != nil)
            #expect(providerRecorder.receivedColors == [.green])

            let nilPreviewSlider = ColorSlider(value: binding, preview: nil)
            #expect(nilPreviewSlider.resolvedPreview(currentColor: .red, dimensions: dimensions) == nil)

            let explicitEmptySlider = ColorSlider(value: binding, preview: EmptyView())
            #expect(explicitEmptySlider.resolvedPreview(currentColor: .red, dimensions: dimensions) == nil)

            let emptyRecorder = PreviewColorRecorder()
            let builderEmptySlider = ColorSlider(value: binding) { color in
                emptyRecorder.makeEmpty(for: color)
            }
            #expect(builderEmptySlider.resolvedPreview(currentColor: .red, dimensions: dimensions) == nil)
            #expect(emptyRecorder.receivedColors.isEmpty)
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

        @MainActor
        @Test("Custom ColorSliderStyle reads DynamicProperty values from the environment")
        func customStyleInstallsDynamicProperties() throws {
            @MainActor
            struct SchemeAwareStyle: ColorSliderStyle {
                @Environment(\.colorScheme) private var colorScheme

                func makeBody(configuration: Configuration) -> some View {
                    Rectangle().fill(colorScheme == .dark ? Color.red : Color.blue)
                }
            }

            func renderCenterPixel(colorScheme: ColorScheme) throws -> (r: UInt8, g: UInt8, b: UInt8) {
                let view = ColorSlider(value: .constant(0.5), preview: nil)
                    .colorSliderStyle(SchemeAwareStyle())
                    .colorSliderDimensions(length: 10.0, thickness: 10.0)
                    .frame(width: 10.0, height: 10.0)
                    .environment(\.colorScheme, colorScheme)

                let renderer = ImageRenderer(content: view)
                renderer.scale = 1.0
                renderer.isOpaque = true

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
                let centerOffset = ((cgImage.height / 2) * cgImage.width + (cgImage.width / 2)) * 4
                return (rawBytes[centerOffset], rawBytes[centerOffset + 1], rawBytes[centerOffset + 2])
            }

            let darkPixel = try renderCenterPixel(colorScheme: .dark)
            #expect(darkPixel.r > 200)
            #expect(darkPixel.b < 100)

            let lightPixel = try renderCenterPixel(colorScheme: .light)
            #expect(lightPixel.b > 200)
            #expect(lightPixel.r < 100)
        }
    }
