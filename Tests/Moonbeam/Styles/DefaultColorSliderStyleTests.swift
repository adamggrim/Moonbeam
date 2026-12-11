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
        #expect(style.thumbShadow == DefaultColorSliderStyle.Shadow())
        #expect(style.liquidGlassThumb == .dragging)
        #expect(style.previewShape == nil)
        #expect(style.previewStroke == nil)
        #expect(style.previewShadow == DefaultColorSliderStyle.Shadow())
    }

    @Test("Fluent builders configure shapes, strokes, shadows, fill and Liquid Glass")
    func fluentBuilders() {
        let customShadow = DefaultColorSliderStyle.Shadow(color: .black, radius: 8, x: 1, y: 2)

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

        let inlineShadowStyle = DefaultColorSliderStyle.automatic
            .trackShadow(color: .black, radius: 8, x: 1, y: 2)
            .thumbShadow(color: .red, radius: 4, x: 0, y: 3)
            .previewShadow(color: .blue, radius: 6)

        #expect(inlineShadowStyle.trackShadow == customShadow)
        #expect(inlineShadowStyle.thumbShadow == DefaultColorSliderStyle.Shadow(color: .red, radius: 4, x: 0, y: 3))
        #expect(inlineShadowStyle.previewShadow == DefaultColorSliderStyle.Shadow(color: .blue, radius: 6))
    }

@MainActor
    @Test("ColorSlider omits preview when hidden and passes currentColor to custom preview builders")
    func colorSliderPreviewResolution() {
        @MainActor final class ColorBox { var colors: [Color] = [] }

        let binding = Binding.constant(0.5)
        let dimensions = ColorSliderDimensions(length: 100.0)

        #expect(ColorSlider(value: binding).resolvedPreview(currentColor: .red, dimensions: dimensions) != nil)
        #expect(
            ColorSlider(value: binding)
                .resolvedPreview(currentColor: .red, dimensions: dimensions, visibility: .visible) != nil
        )
        #expect(
            ColorSlider(value: binding)
                .resolvedPreview(currentColor: .red, dimensions: dimensions, visibility: .hidden) == nil
        )

        let convenienceBox = ColorBox()
        let customSlider = ColorSlider(value: binding) { color in
            let _ = convenienceBox.colors.append(color)
            Rectangle().fill(color)
        }
        #expect(convenienceBox.colors.isEmpty)
        #expect(
            customSlider.resolvedPreview(currentColor: .red, dimensions: dimensions, visibility: .hidden) == nil
        )
        #expect(convenienceBox.colors.isEmpty)
        #expect(customSlider.resolvedPreview(currentColor: .red, dimensions: dimensions) != nil)
        #expect(customSlider.resolvedPreview(currentColor: .blue, dimensions: dimensions) != nil)
        #expect(convenienceBox.colors == [.red, .blue])

        let providerBox = ColorBox()
        let providerSlider = ColorSlider(
            value: binding,
            colorProvider: ColorGradient(colors: [.orange, .purple])
        ) { color in
            let _ = providerBox.colors.append(color)
            Rectangle().fill(color)
        }
        #expect(providerBox.colors.isEmpty)
        #expect(providerSlider.resolvedPreview(currentColor: .green, dimensions: dimensions) != nil)
        #expect(providerBox.colors == [.green])

        let emptyBox = ColorBox()
        let builderEmptySlider = ColorSlider(value: binding) { color in
            let _ = emptyBox.colors.append(color)
            EmptyView()
        }
        #expect(builderEmptySlider.resolvedPreview(currentColor: .red, dimensions: dimensions) == nil)
        #expect(emptyBox.colors.isEmpty)
    }

    @MainActor
    @Test("DefaultColorSliderStyle skips preview stroke and shadow when preview is nil or conditionally empty")
    func defaultStyleOmitsEmptyPreviewWrappers() throws {
        @ViewBuilder
        func conditionalEmptyPreview(_ color: Color, show: Bool) -> some View {
            if show {
                Rectangle().fill(color)
            }
        }

        let style = DefaultColorSliderStyle.automatic
            .thumbFill(.clear)
            .thumbShadow(nil)
            .liquidGlassThumb(.disabled)
            .previewStroke(.red, lineWidth: 6.0)
            .previewShadow(color: .red, radius: 6.0)

        func makeConfiguration(preview: ColorSliderStyleConfiguration.Preview?) -> ColorSliderStyleConfiguration {
            ColorSliderStyleConfiguration(
                value: 0.5,
                color: .red,
                isDragging: true,
                axis: .horizontal,
                layoutDirection: .leftToRight,
                thumbStyle: .standard,
                trackSize: CGSize(width: 100.0, height: 20.0),
                thumbOffset: .zero,
                thumbMainAxisOffset: 40.0,
                thumbMainAxisBounds: 0.0...80.0,
                thumbSize: CGSize(width: 20.0, height: 20.0),
                allowsRubberBanding: false,
                previewOffset: .zero,
                previewScaleAnchor: .center,
                colorCount: 0,
                track: ColorSliderStyleConfiguration.Track(
                    Color.clear.frame(width: 100.0, height: 20.0)
                ),
                thumb: ColorSliderStyleConfiguration.Thumb(
                    Color.clear.frame(width: 20.0, height: 20.0)
                ),
                preview: preview
            )
        }

        let nilPreviewRendered = try renderSRGBBytes(
            of: style.makeBody(configuration: makeConfiguration(preview: nil)).frame(width: 120.0, height: 60.0),
            isOpaque: false
        )
        #expect(nilPreviewRendered.bytes.allSatisfy { $0 == 0 })

        let conditionalEmpty = ColorSliderStyleConfiguration.Preview(
            conditionalEmptyPreview(.red, show: false)
        )
        let conditionalEmptyRendered = try renderSRGBBytes(
            of: style.makeBody(configuration: makeConfiguration(preview: conditionalEmpty))
                .frame(width: 120.0, height: 60.0),
            isOpaque: false
        )
        #expect(conditionalEmptyRendered.bytes.allSatisfy { $0 == 0 })
    }

    @MainActor
    @Test("colorSliderPreviewVisibility controls whether configuration.preview is provided to styles")
    func previewVisibilityModifierControlsPreview() throws {
        @MainActor
        struct PreviewPresenceStyle: ColorSliderStyle {
            func makeBody(configuration: Configuration) -> some View {
                Rectangle().fill(
                    configuration.preview == nil
                        ? Color(.sRGB, red: 0.0, green: 1.0, blue: 0.0)
                        : Color(.sRGB, red: 1.0, green: 0.0, blue: 0.0)
                )
            }
        }

        func centerPixel(visibility: Visibility) throws -> (r: UInt8, g: UInt8) {
            let view = ColorSlider(value: .constant(0.5))
                .colorSliderPreviewVisibility(visibility)
                .colorSliderStyle(PreviewPresenceStyle())
                .colorSliderTrackDimensions(length: 10.0, thickness: 10.0)
                .frame(width: 10.0, height: 10.0)
            let rendered = try renderSRGBBytes(of: view, isOpaque: true)
            let offset = ((rendered.height / 2) * rendered.width + (rendered.width / 2)) * 4
            return (rendered.bytes[offset], rendered.bytes[offset + 1])
        }

        let hiddenPixel = try centerPixel(visibility: .hidden)
        #expect(hiddenPixel.g > 200)
        #expect(hiddenPixel.r < 100)

        let automaticPixel = try centerPixel(visibility: .automatic)
        #expect(automaticPixel.r > 200)
        #expect(automaticPixel.g < 100)

        let visiblePixel = try centerPixel(visibility: .visible)
            #expect(visiblePixel.r > 200)
            #expect(visiblePixel.g < 100)
        }

        @MainActor
        @Test("DefaultColorSliderStyle renders idle preview only when visibility is .visible")
        func defaultStyleRendersAlwaysVisiblePreview() throws {
            let red = Color(.sRGB, red: 1.0, green: 0.0, blue: 0.0)
            let provider = ColorGradient(colors: [red, red], colorSpace: .rgb, gamut: .sRGB)
            let style = DefaultColorSliderStyle.automatic
                .thumbFill(.clear)
                .thumbShadow(nil)
                .liquidGlassThumb(.disabled)
                .previewShadow(nil)

            func previewCenterPixel(visibility: Visibility) throws -> (r: UInt8, a: UInt8) {
                let view = ColorSlider(value: .constant(0.5), colorProvider: provider)
                    .colorSliderStyle(style)
                    .colorSliderTrackDimensions(length: 100.0, thickness: 20.0)
                    .colorSliderThumbDimensions(thickness: 20.0, length: 20.0)
                    .colorSliderPreviewSize(20.0)
                    .colorSliderPreviewPosition(.topLeading, spacing: 10.0)
                    .colorSliderPreviewVisibility(visibility)
                    .padding(40.0)
                let rendered = try renderSRGBBytes(of: view, isOpaque: false)
                let offset = (20 * rendered.width + 90) * 4
                return (rendered.bytes[offset], rendered.bytes[offset + 3])
            }

            let automaticIdle = try previewCenterPixel(visibility: .automatic)
            #expect(automaticIdle.a == 0)

            let visibleIdle = try previewCenterPixel(visibility: .visible)
            #expect(visibleIdle.a > 200)
            #expect(visibleIdle.r > 200)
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

        func centerPixel(for colorScheme: ColorScheme) throws -> (r: UInt8, b: UInt8) {
            let view = ColorSlider(value: .constant(0.5))
                .colorSliderPreviewVisibility(.hidden)
                .colorSliderStyle(SchemeAwareStyle())
                .colorSliderTrackDimensions(length: 10.0, thickness: 10.0)
                .frame(width: 10.0, height: 10.0)
                .environment(\.colorScheme, colorScheme)
            let rendered = try renderSRGBBytes(of: view, isOpaque: true)
            let offset = ((rendered.height / 2) * rendered.width + (rendered.width / 2)) * 4
            return (rendered.bytes[offset], rendered.bytes[offset + 2])
        }

        let darkPixel = try centerPixel(for: .dark)
        #expect(darkPixel.r > 200)
        #expect(darkPixel.b < 100)

        let lightPixel = try centerPixel(for: .light)
        #expect(lightPixel.b > 200)
        #expect(lightPixel.r < 100)
    }

    @MainActor
    @Test("ColorSliderStyleConfiguration exposes trackSize, thumb bounds and boundary squash state to custom styles")
    func configurationExposesGeometryAndBoundaryState() throws {
        @MainActor
        struct MetricsCheckingStyle: ColorSliderStyle {
            func makeBody(configuration: Configuration) -> some View {
                let metricsMatch = configuration.trackSize == CGSize(width: 120.0, height: 20.0)
                    && configuration.thumbSize == CGSize(width: 20.0, height: 40.0)
                    && configuration.thumbMainAxisBounds == 0.0...100.0
                    && abs(configuration.thumbMainAxisOffset - 50.0) < 0.001
                    && configuration.allowsRubberBanding

                let overshot = configuration.thumbBoundaryState(for: -12.0)
                let restingArea = configuration.thumbSize.width * configuration.thumbSize.height
                let boundaryMatches = overshot.clampedOffset == 0.0
                    && overshot.alignment == .leading
                    && overshot.squashedSize.width < configuration.thumbSize.width
                    && abs((overshot.squashedSize.width * overshot.squashedSize.height) - restingArea) < 0.001

                let disabledSquash = configuration.thumbBoundaryState(for: -12.0, maxSquash: 0.0)
                let overrideMatches = disabledSquash.clampedOffset == -12.0
                    && disabledSquash.squashedSize == configuration.thumbSize
                    && disabledSquash.alignment == .center

                Rectangle().fill(
                    (metricsMatch && boundaryMatches && overrideMatches)
                        ? Color(.sRGB, red: 0.0, green: 1.0, blue: 0.0)
                        : Color(.sRGB, red: 1.0, green: 0.0, blue: 0.0)
                )
            }
        }

        let view = ColorSlider(value: .constant(0.5))
            .colorSliderStyle(MetricsCheckingStyle())
            .colorSliderTrackDimensions(length: 120.0, thickness: 20.0)
            .colorSliderThumbDimensions(thickness: 20.0, length: 40.0)
            .colorSliderAllowsRubberBanding(true)
            .frame(width: 10.0, height: 10.0)

        let rendered = try renderSRGBBytes(of: view, isOpaque: true)
        let offset = ((rendered.height / 2) * rendered.width + (rendered.width / 2)) * 4
        #expect(rendered.bytes[offset] < 50)
        #expect(rendered.bytes[offset + 1] > 200)
    }

    @MainActor
    private func renderSRGBBytes<V: View>(
        of view: V,
        isOpaque: Bool
    ) throws -> (bytes: [UInt8], width: Int, height: Int) {
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1.0
        renderer.isOpaque = isOpaque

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
        return (rawBytes, cgImage.width, cgImage.height)
    }
}
