import CoreGraphics
import SwiftUI
import Testing
@testable import Moonbeam

@MainActor
@Suite struct ColorSliderVisualRegressionTests {
    private struct PixelRGBA {
        let r: Double
        let g: Double
        let b: Double
        let a: Double

        var chroma: Double {
            max(r, max(g, b)) - min(r, min(g, b))
        }
    }

    private struct RenderedImage {
        let pixels: [PixelRGBA]
        let width: Int
        let height: Int

        func pixel(x: Int, y: Int) -> PixelRGBA {
            pixels[(y * width) + x]
        }
    }

    @Test("Composed horizontal and vertical sliders orient track progression and thumb position")
    func horizontalAndVerticalComposedSliders() throws {
        let provider = ColorGradient(
            colors: [
                Color(.sRGB, red: 1.0, green: 0.0, blue: 0.0),
                Color(.sRGB, red: 0.0, green: 0.0, blue: 1.0),
            ],
            colorSpace: .rgb,
            gamut: .sRGB
        )
        let style = DefaultColorSliderStyle.automatic
            .thumbFill(Color(.sRGB, red: 0.0, green: 1.0, blue: 0.0))
            .thumbShadow(nil)
            .liquidGlassThumb(.disabled)

        let horizontalStart = try renderSRGB(
            of: ColorSlider(value: .constant(0.0), colorProvider: provider, axis: .horizontal)
                .colorSliderStyle(style)
                .colorSliderTrackDimensions(length: 200.0, thickness: 20.0)
                .colorSliderThumbDimensions(thickness: 20.0, length: 20.0),
            isOpaque: false
        )
        #expect(horizontalStart.width == 200)
        #expect(horizontalStart.height == 20)
        #expect(horizontalStart.pixel(x: 10, y: 10).g > 0.85)
        #expect(horizontalStart.pixel(x: 185, y: 10).b > 0.8)

        let horizontalEnd = try renderSRGB(
            of: ColorSlider(value: .constant(1.0), colorProvider: provider, axis: .horizontal)
                .colorSliderStyle(style)
                .colorSliderTrackDimensions(length: 200.0, thickness: 20.0)
                .colorSliderThumbDimensions(thickness: 20.0, length: 20.0),
            isOpaque: false
        )
        #expect(horizontalEnd.pixel(x: 15, y: 10).r > 0.8)
        #expect(horizontalEnd.pixel(x: 190, y: 10).g > 0.85)

        let verticalStart = try renderSRGB(
            of: ColorSlider(value: .constant(0.0), colorProvider: provider, axis: .vertical)
                .colorSliderStyle(style)
                .colorSliderTrackDimensions(length: 200.0, thickness: 20.0)
                .colorSliderThumbDimensions(thickness: 20.0, length: 20.0),
            isOpaque: false
        )
        #expect(verticalStart.width == 20)
        #expect(verticalStart.height == 200)
        #expect(verticalStart.pixel(x: 10, y: 190).g > 0.85)
        #expect(verticalStart.pixel(x: 10, y: 15).b > 0.8)

        let verticalEnd = try renderSRGB(
            of: ColorSlider(value: .constant(1.0), colorProvider: provider, axis: .vertical)
                .colorSliderStyle(style)
                .colorSliderTrackDimensions(length: 200.0, thickness: 20.0)
                .colorSliderThumbDimensions(thickness: 20.0, length: 20.0),
            isOpaque: false
        )
        #expect(verticalEnd.pixel(x: 10, y: 185).r > 0.8)
        #expect(verticalEnd.pixel(x: 10, y: 10).g > 0.85)
    }

    @Test("Color outline thumb morphs outer corners between rounded endpoints and sharp interior blocks")
    func colorOutlineCornerMorphing() throws {
        let provider = HardEdgeColors(colors: Array(repeating: Color.clear, count: 4))
        let style = DefaultColorSliderStyle.automatic
            .thumbFill(Color(.sRGB, red: 1.0, green: 0.0, blue: 0.0))
            .thumbShadow(nil)

        func renderHorizontal(value: Double) throws -> RenderedImage {
            try renderSRGB(
                of: ColorSlider(value: .constant(value), colorProvider: provider, axis: .horizontal)
                    .colorSliderStyle(style)
                    .colorSliderThumbStyle(.colorOutline(lineWidth: 4.0, padding: 4.0))
                    .colorSliderTrackDimensions(length: 200.0, thickness: 20.0)
                    .padding(20.0),
                isOpaque: false
            )
        }

        // First block: leading corners rounded, trailing corners sharp.
        let first = try renderHorizontal(value: 0.5 / 4.0)
        #expect(first.pixel(x: 14, y: 22).r < 0.05)
        #expect(first.pixel(x: 75, y: 22).r > 0.8)

        // Middle block: both leading and trailing corners sharp.
        let middle = try renderHorizontal(value: 1.5 / 4.0)
        #expect(middle.pixel(x: 64, y: 22).r > 0.8)
        #expect(middle.pixel(x: 125, y: 22).r > 0.8)

        // Last block: leading corners sharp, trailing corners rounded.
        let last = try renderHorizontal(value: 3.5 / 4.0)
        #expect(last.pixel(x: 164, y: 22).r > 0.8)
        #expect(last.pixel(x: 225, y: 22).r < 0.05)

        func renderVertical(value: Double) throws -> RenderedImage {
            try renderSRGB(
                of: ColorSlider(value: .constant(value), colorProvider: provider, axis: .vertical)
                    .colorSliderStyle(style)
                    .colorSliderThumbStyle(.colorOutline(lineWidth: 4.0, padding: 4.0))
                    .colorSliderTrackDimensions(length: 200.0, thickness: 20.0)
                    .padding(20.0),
                isOpaque: false
            )
        }

        // Vertical first (bottom) block: top corners sharp, bottom corners rounded.
        let verticalBottom = try renderVertical(value: 0.5 / 4.0)
        #expect(verticalBottom.pixel(x: 22, y: 164).r > 0.8)
        #expect(verticalBottom.pixel(x: 22, y: 225).r < 0.05)

        // Vertical last (top) block: top corners rounded, bottom corners sharp.
        let verticalTop = try renderVertical(value: 3.5 / 4.0)
        #expect(verticalTop.pixel(x: 22, y: 14).r < 0.05)
        #expect(verticalTop.pixel(x: 22, y: 75).r > 0.8)
    }

    @Test("All five ControlSize tiers scale composed slider cross-axis dimensions monotonically")
    func allControlSizeTiersScaleMonotonically() throws {
        let tiers: [ControlSize] = [.mini, .small, .regular, .large, .extraLarge]
        let style = DefaultColorSliderStyle.automatic
            .thumbShadow(nil)
            .liquidGlassThumb(.disabled)

        var previousHeight = 0
        var previousOpaquePixels = 0

        for tier in tiers {
            let rendered = try renderSRGB(
                of: ColorSlider(value: .constant(0.5), colorProvider: .hsb(gamut: .sRGB))
                    .colorSliderStyle(style)
                    .colorSliderTrackDimensions(length: 160.0)
                    .controlSize(tier),
                isOpaque: false
            )

            let expectedHeight = Int(ColorSliderDimensions().resolvedCrossAxisLength(for: tier))
            let opaquePixels = rendered.pixels.count { $0.a > 0.5 }

            #expect(rendered.width == 160)
            #expect(rendered.height == expectedHeight)
            #expect(rendered.height > previousHeight)
            #expect(opaquePixels > previousOpaquePixels)

            previousHeight = rendered.height
            previousOpaquePixels = opaquePixels
        }
    }

    @Test("Disabled state desaturates and dims composed sliders")
    func disabledStateDesaturatesAndDims() throws {
        let provider = ColorGradient(
            colors: [
                Color(.sRGB, red: 1.0, green: 0.0, blue: 0.0),
                Color(.sRGB, red: 0.0, green: 0.0, blue: 1.0),
            ],
            colorSpace: .rgb,
            gamut: .sRGB
        )
        let style = DefaultColorSliderStyle.automatic
            .thumbShadow(nil)
            .liquidGlassThumb(.disabled)

        func render(disabled: Bool) throws -> RenderedImage {
            try renderSRGB(
                of: ColorSlider(value: .constant(0.0), colorProvider: provider)
                    .colorSliderStyle(style)
                    .colorSliderTrackDimensions(length: 200.0, thickness: 20.0)
                    .colorSliderThumbDimensions(thickness: 20.0, length: 20.0)
                    .disabled(disabled),
                isOpaque: false
            )
        }

        let enabledPixel = try render(disabled: false).pixel(x: 185, y: 10)
        let disabledPixel = try render(disabled: true).pixel(x: 185, y: 10)

        #expect(enabledPixel.a > 0.95)
        #expect(enabledPixel.chroma > 0.7)

        #expect(disabledPixel.a > 0.35 && disabledPixel.a < 0.65)
        #expect(disabledPixel.chroma < 0.05)
    }

    @Test("Composed slider adapts dynamic provider colors between Light Mode and Dark Mode")
    func lightAndDarkModeAppearance() throws {
        let provider = ColorGradient(
            colors: [.primary, .primary],
            colorSpace: .oklab,
            gamut: .sRGB
        )
        let style = DefaultColorSliderStyle.automatic
            .thumbShadow(nil)
            .liquidGlassThumb(.disabled)

        func trackPixel(for colorScheme: ColorScheme) throws -> PixelRGBA {
            let rendered = try renderSRGB(
                of: ColorSlider(value: .constant(0.0), colorProvider: provider)
                    .colorSliderStyle(style)
                    .colorSliderTrackDimensions(length: 200.0, thickness: 20.0)
                    .colorSliderThumbDimensions(thickness: 20.0, length: 20.0)
                    .environment(\.colorScheme, colorScheme),
                isOpaque: false
            )
            return rendered.pixel(x: 180, y: 10)
        }

        let lightPixel = try trackPixel(for: .light)
        let darkPixel = try trackPixel(for: .dark)

        #expect(lightPixel.r < 0.2 && lightPixel.g < 0.2 && lightPixel.b < 0.2)
        #expect(darkPixel.r > 0.8 && darkPixel.g > 0.8 && darkPixel.b > 0.8)
    }

    private func renderSRGB<V: View>(
        of view: V,
        isOpaque: Bool
    ) throws -> RenderedImage {
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1.0
        renderer.isOpaque = isOpaque
        renderer.colorMode = .nonLinear

        let cgImage = try #require(renderer.cgImage)
        let width = cgImage.width
        let height = cgImage.height
        let bytesPerRow = width * 4
        var rawBytes = [UInt8](repeating: 0, count: bytesPerRow * height)

        let colorSpace = try #require(CGColorSpace(name: CGColorSpace.sRGB))
        let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue
            | CGBitmapInfo.byteOrder32Big.rawValue

        let drew = rawBytes.withUnsafeMutableBytes { buffer -> Bool in
            guard let baseAddress = buffer.baseAddress,
                  let context = CGContext(
                      data: baseAddress,
                      width: width,
                      height: height,
                      bitsPerComponent: 8,
                      bytesPerRow: bytesPerRow,
                      space: colorSpace,
                      bitmapInfo: bitmapInfo
                  )
            else {
                return false
            }
            context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }

        try #require(drew)

        var pixels: [PixelRGBA] = []
        pixels.reserveCapacity(width * height)
        for i in stride(from: 0, to: rawBytes.count, by: 4) {
            pixels.append(
                PixelRGBA(
                    r: Double(rawBytes[i]) / 255.0,
                    g: Double(rawBytes[i + 1]) / 255.0,
                    b: Double(rawBytes[i + 2]) / 255.0,
                    a: Double(rawBytes[i + 3]) / 255.0
                )
            )
        }

        return RenderedImage(pixels: pixels, width: width, height: height)
    }
}
