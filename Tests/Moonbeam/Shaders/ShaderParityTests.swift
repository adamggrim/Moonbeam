import CoreGraphics
import Foundation
import SwiftUI
import Testing
@testable import Moonbeam

@MainActor
@Suite struct ShaderParityTests {
    private struct PixelRGBA {
        let r: Double
        let g: Double
        let b: Double
        let a: Double
    }

    /// Tolerance absorbs FP16 (`half4`) shader precision, 8-bit `ImageRenderer`
    /// quantization (~0.004 per step) and minor GPU/CPU math differences.
    private static let channelTolerance: Double = 0.02

    // MARK: - gradientShader parity

    @Test(
        "gradientShader matches Swift evaluation across color spaces and orientations",
        arguments: [
            (ColorGradient.ColorSpace.rgb, Axis.horizontal),
            (ColorGradient.ColorSpace.rgb, Axis.vertical),
            (ColorGradient.ColorSpace.oklab, Axis.horizontal),
            (ColorGradient.ColorSpace.oklab, Axis.vertical),
            (ColorGradient.ColorSpace.oklch, Axis.horizontal),
            (ColorGradient.ColorSpace.oklch, Axis.vertical),
        ]
    )
    func gradientShaderColorSpaceAndAxisParity(
        colorSpace: ColorGradient.ColorSpace,
        axis: Axis
    ) throws {
        let provider = ColorGradient(
            colors: [.orange, .purple, .blue],
            colorSpace: colorSpace,
            gamut: .sRGB
        )

        try assertShaderParity(for: provider, axis: axis)
    }

    @Test("gradientShader matches Swift evaluation for Oklch achromatic hue carry-over")
    func gradientShaderOklchAchromaticParity() throws {
        let provider = ColorGradient(
            colors: [.purple, .white],
            colorSpace: .oklch,
            gamut: .sRGB
        )

        try assertShaderParity(for: provider, axis: .horizontal)
    }

    @Test("gradientShader matches Swift evaluation when distributesEvenly is enabled")
    func gradientShaderDistributesEvenlyParity() throws {
        let provider = ColorGradient(
            colors: [.red, .green, .blue],
            colorSpace: .oklab,
            distributesEvenly: true,
            gamut: .sRGB
        )

        try assertShaderParity(for: provider, axis: .horizontal)
    }

    @Test("gradientShader matches Swift evaluation for translucent colors")
    func gradientShaderTranslucentParity() throws {
        let provider = ColorGradient(
            colors: [
                Color(.sRGB, red: 1.0, green: 0.0, blue: 0.0, opacity: 0.2),
                Color(.sRGB, red: 0.0, green: 0.0, blue: 1.0, opacity: 0.8),
            ],
            colorSpace: .oklch,
            gamut: .sRGB
        )

        try assertShaderParity(for: provider, axis: .horizontal, isOpaque: false)
    }

    @Test(
        "gradientShader matches Swift evaluation in Display P3 gamut across color spaces",
        arguments: [
            ColorGradient.ColorSpace.rgb,
            ColorGradient.ColorSpace.oklab,
            ColorGradient.ColorSpace.oklch,
        ]
    )
    func gradientShaderDisplayP3Parity(colorSpace: ColorGradient.ColorSpace) throws {
        let provider = ColorGradient(
            colors: [
                Color(.displayP3, red: 0.8, green: 0.3, blue: 0.2),
                Color(.displayP3, red: 0.2, green: 0.6, blue: 0.8),
            ],
            colorSpace: colorSpace,
            gamut: .displayP3
        )

        try assertShaderParity(for: provider, axis: .horizontal)
    }

    // MARK: - spectrumShader parity

    @Test(
        "spectrumShader HSB matches Swift evaluation across orientations",
        arguments: [Axis.horizontal, Axis.vertical]
    )
    func spectrumShaderHSBParity(axis: Axis) throws {
        let provider = ColorSpectrum.hsb(
            startHue: 0.0,
            endHue: 1.0,
            saturation: 0.85,
            brightness: 0.9,
            gamut: .sRGB
        )

        try assertShaderParity(for: provider, axis: axis)
    }

    @Test(
        "spectrumShader HSB matches Swift evaluation in Display P3 gamut",
        arguments: [Axis.horizontal, Axis.vertical]
    )
    func spectrumShaderHSBDisplayP3Parity(axis: Axis) throws {
        let provider = ColorSpectrum.hsb(
            startHue: 0.0,
            endHue: 1.0,
            saturation: 1.0,
            brightness: 1.0,
            gamut: .displayP3
        )

        try assertShaderParity(for: provider, axis: axis)
    }

    @Test("spectrumShader HSB matches Swift evaluation with multi-section monochrome endpoints")
    func spectrumShaderHSBMonochromeSectionsParity() throws {
        let provider = ColorSpectrum.hsb(
            startSections: [.black(fraction: 0.15), .white(fraction: 0.15)],
            endSections: [.white(fraction: 0.15), .black(fraction: 0.1)],
            startHue: 0.0,
            endHue: 1.0,
            gamut: .sRGB
        )

        try assertShaderParity(for: provider, axis: .horizontal)
    }

    @Test("spectrumShader HSB matches Swift evaluation with simultaneous one-way and two-way bends")
    func spectrumShaderHSBBendsParity() throws {
        let provider = ColorSpectrum.hsb(
            startSections: [.black(fraction: 0.1)],
            endSections: [.white(fraction: 0.1)],
            startHue: 0.0,
            endHue: 1.0,
            gamut: .sRGB,
            saturationBends: [
                .oneWay(startHue: 0.0, endHue: 0.2, target: 0.4),
                .twoWay(startHue: 0.35, endHue: 0.65, target: 0.3)
            ],
            brightnessBends: [
                .twoWay(startHue: 0.5, endHue: 0.8, target: 0.4),
                .oneWay(startHue: 0.85, endHue: 1.0, target: 0.5)
            ]
        )

        try assertShaderParity(for: provider, axis: .horizontal)
    }

    @Test("spectrumShader HSB matches Swift evaluation for full-span one-way bends with end sections")
    func spectrumShaderFullSpanOneWayBendParity() throws {
        let provider = ColorSpectrum.hsb(
            startSections: [.black(fraction: 0.15)],
            endSections: [.white(fraction: 0.15)],
            startHue: 0.0,
            endHue: 1.0,
            gamut: .sRGB,
            saturationBends: [
                .oneWay(startHue: 0.0, endHue: 1.0, target: 0.2)
            ],
            brightnessBends: [
                .oneWay(startHue: 0.0, endHue: 1.0, target: 0.3)
            ]
        )

        try assertShaderParity(for: provider, axis: .horizontal)
    }

    @Test("spectrumShader HSB matches Swift evaluation for reversed hue range with bends")
    func spectrumShaderReversedHSBBendsParity() throws {
        let provider = ColorSpectrum.hsb(
            startHue: 0.9,
            endHue: 0.1,
            gamut: .sRGB,
            saturationBends: [
                .oneWay(startHue: 0.5, endHue: 0.9, target: 0.25),
                .oneWay(startHue: 0.5, endHue: 0.1, target: 0.35)
            ]
        )

        try assertShaderParity(for: provider, axis: .horizontal)
    }

    @Test(
        "spectrumShader Oklch matches Swift evaluation across gamuts and bends",
        arguments: [ColorSliderGamut.sRGB, ColorSliderGamut.displayP3]
    )
    func spectrumShaderOklchParity(gamut: ColorSliderGamut) throws {
        let provider = ColorSpectrum.oklch(
            startSections: [.black(fraction: 0.12)],
            endSections: [.white(fraction: 0.12)],
            lightness: 0.65,
            chroma: 0.3,
            startHue: 0.0,
            endHue: 1.0,
            gamut: gamut,
            lightnessBends: [
                .twoWay(startHue: 0.2, endHue: 0.5, target: 0.8)
            ],
            chromaBends: [
                .oneWay(startHue: 0.0, endHue: 0.25, target: 0.05)
            ]
        )

        try assertShaderParity(for: provider, axis: .horizontal)
    }

    @Test("spectrumShader returns transparent pixels when SpectrumShaderData buffer is truncated")
    func spectrumShaderTruncatedDataReturnsTransparent() throws {
        let size = CGSize(width: 16, height: 4)
        let truncated = Data([0x01, 0x02])
        let shader = ShaderLibrary.bundle(.module).spectrumShader(
            .float2(size.width, size.height),
            .float(0.0),
            .data(truncated),
            .data(truncated),
            .data(truncated),
            .data(truncated),
            .data(truncated)
        )

        let renderer = ImageRenderer(
            content: Rectangle()
                .fill(Color.white)
                .colorEffect(shader)
                .frame(width: size.width, height: size.height)
        )
        renderer.scale = 1.0
        renderer.isOpaque = false
        renderer.colorMode = .nonLinear

        let cgImage = try #require(renderer.cgImage)
        let pixels = try extractSRGBPixels(from: cgImage)

        for pixel in pixels {
            #expect(abs(pixel.r) <= Self.channelTolerance)
            #expect(abs(pixel.g) <= Self.channelTolerance)
            #expect(abs(pixel.b) <= Self.channelTolerance)
            #expect(abs(pixel.a) <= Self.channelTolerance)
        }
    }

    @Test("spectrumShader clamps section and bend counts to actual buffer byte lengths")
    func spectrumShaderClampsOverreportedBufferCounts() throws {
        let width = 64
        let height = 4
        let size = CGSize(width: CGFloat(width), height: CGFloat(height))
        let shaderData = encodeSpectrumData(
            colorSpace: .hsb,
            gamut: .sRGB,
            startSections: [.black(fraction: 0.2)],
            endSections: [.white(fraction: 0.2)],
            startHue: 0.0,
            endHue: 1.0,
            primaryValue: 1.0,
            secondaryValue: 1.0,
            primaryBendsCount: 3,
            secondaryBendsCount: 3
        )
        let truncatedBuffer = Data([0x00])
        let shader = ShaderLibrary.bundle(.module).spectrumShader(
            .float2(size.width, size.height),
            .float(0.0),
            .data(shaderData),
            .data(truncatedBuffer),
            .data(truncatedBuffer),
            .data(truncatedBuffer),
            .data(truncatedBuffer)
        )

        let renderer = ImageRenderer(
            content: Rectangle()
                .fill(Color.white)
                .colorEffect(shader)
                .frame(width: size.width, height: size.height)
        )
        renderer.scale = 1.0
        renderer.isOpaque = false
        renderer.colorMode = .nonLinear

        let cgImage = try #require(renderer.cgImage)
        let pixels = try extractSRGBPixels(from: cgImage)
        let rowOffset = (height / 2) * width

        for edgePixel in [pixels[rowOffset], pixels[rowOffset + width - 1]] {
            #expect(abs(edgePixel.a) <= Self.channelTolerance)
        }

        let midX = width / 2
        let midPosition = (Double(midX) + 0.5) / Double(width)
        let expectedHue = (midPosition - 0.2) / 0.6
        let cpu = expectedPremultipliedSRGB(
            from: ColorSpaceConverter.hsbToColor(
                hue: expectedHue,
                saturation: 1.0,
                brightness: 1.0,
                gamut: .sRGB
            ),
            in: EnvironmentValues()
        )
        let gpu = pixels[rowOffset + midX]

        #expect(abs(gpu.r - cpu.r) <= Self.channelTolerance)
        #expect(abs(gpu.g - cpu.g) <= Self.channelTolerance)
        #expect(abs(gpu.b - cpu.b) <= Self.channelTolerance)
        #expect(abs(gpu.a - cpu.a) <= Self.channelTolerance)
    }

    // MARK: - Rendering & comparison helper

    private func assertShaderParity(
        for provider: some ColorSliderProvider,
        axis: Axis,
        length: Int = 256,
        thickness: Int = 4,
        isOpaque: Bool = true,
        tolerance: Double = channelTolerance,
        sourceLocation: SourceLocation = #_sourceLocation
    ) throws {
        let environment = EnvironmentValues()
        let view = TrackView(
            colorProvider: provider,
            dimensions: ColorSliderDimensions(
                length: CGFloat(length),
                thickness: CGFloat(thickness)
            ),
            axis: axis
        )
        .environment(\.colorScheme, .light)

        let renderer = ImageRenderer(content: view)
        renderer.scale = 1.0
        renderer.isOpaque = isOpaque
        renderer.colorMode = .nonLinear

        let cgImage = try #require(
            renderer.cgImage,
            "ImageRenderer failed to rasterize TrackView shader.",
            sourceLocation: sourceLocation
        )

        let expectedWidth = axis == .horizontal ? length : thickness
        let expectedHeight = axis == .horizontal ? thickness : length
        #expect(cgImage.width == expectedWidth, sourceLocation: sourceLocation)
        #expect(cgImage.height == expectedHeight, sourceLocation: sourceLocation)

        let pixels = try extractSRGBPixels(from: cgImage)
        let sampleIndices = Set(stride(from: 0, to: length, by: 4)).union([0, length - 1]).sorted()
        let midCrossIndex = thickness / 2

        for index in sampleIndices {
            let x = axis == .horizontal ? index : midCrossIndex
            let y = axis == .horizontal ? midCrossIndex : index

            // SwiftUI colorEffect evaluates each pixel at its center (index + 0.5).
            let normalizedPosition: Double = axis == .horizontal
                ? (Double(x) + 0.5) / Double(expectedWidth)
                : 1.0 - ((Double(y) + 0.5) / Double(expectedHeight))

            let gpu = pixels[(y * expectedWidth) + x]
            let cpu = expectedPremultipliedSRGB(
                from: provider.color(at: normalizedPosition, in: environment),
                in: environment
            )

            let deltaR = abs(gpu.r - cpu.r)
            let deltaG = abs(gpu.g - cpu.g)
            let deltaB = abs(gpu.b - cpu.b)
            let deltaA = abs(gpu.a - cpu.a)
            let maxDelta = max(max(deltaR, deltaG), max(deltaB, deltaA))

            #expect(
                maxDelta <= tolerance,
                """
                Pixel mismatch at index \(index) (t=\(normalizedPosition)):
                GPU=(\(gpu.r), \(gpu.g), \(gpu.b), \(gpu.a))
                CPU=(\(cpu.r), \(cpu.g), \(cpu.b), \(cpu.a))
                maxDelta=\(maxDelta)
                """,
                sourceLocation: sourceLocation
            )
        }
    }

    private func extractSRGBPixels(from image: CGImage) throws -> [PixelRGBA] {
        let width = image.width
        let height = image.height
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

            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }

        try #require(drew, "Failed to draw CGImage into sRGB bitmap context.")

        var result: [PixelRGBA] = []
        result.reserveCapacity(width * height)

        for i in stride(from: 0, to: rawBytes.count, by: 4) {
            result.append(
                PixelRGBA(
                    r: Double(rawBytes[i]) / 255.0,
                    g: Double(rawBytes[i + 1]) / 255.0,
                    b: Double(rawBytes[i + 2]) / 255.0,
                    a: Double(rawBytes[i + 3]) / 255.0
                )
            )
        }

        return result
    }

    private func expectedPremultipliedSRGB(
        from color: Color,
        in environment: EnvironmentValues
    ) -> PixelRGBA {
        let resolved = color.resolve(in: environment)
        let alpha = min(max(Double(resolved.opacity), 0.0), 1.0)
        let red = min(max(Double(resolved.red), 0.0), 1.0) * alpha
        let green = min(max(Double(resolved.green), 0.0), 1.0) * alpha
        let blue = min(max(Double(resolved.blue), 0.0), 1.0) * alpha
        return PixelRGBA(r: red, g: green, b: blue, a: alpha)
    }
}
