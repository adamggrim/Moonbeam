import CoreGraphics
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
        "gradientShader matches Swift fallback across color spaces and orientations",
        arguments: [
            (GradientColorSpace.rgb, Axis.horizontal),
            (GradientColorSpace.rgb, Axis.vertical),
            (GradientColorSpace.oklab, Axis.horizontal),
            (GradientColorSpace.oklab, Axis.vertical),
            (GradientColorSpace.oklch, Axis.horizontal),
            (GradientColorSpace.oklch, Axis.vertical),
        ]
    )
    func gradientShaderColorSpaceAndAxisParity(
        colorSpace: GradientColorSpace,
        axis: Axis
    ) throws {
        let provider = ColorGradient(
            colors: [.orange, .purple, .blue],
            colorSpace: colorSpace,
            gamut: .sRGB
        )

        try assertShaderParity(for: provider, axis: axis)
    }

    @Test("gradientShader matches Swift fallback for Oklch achromatic hue carry-over")
    func gradientShaderOklchAchromaticParity() throws {
        let provider = ColorGradient(
            colors: [.purple, .white],
            colorSpace: .oklch,
            gamut: .sRGB
        )

        try assertShaderParity(for: provider, axis: .horizontal)
    }

    @Test("gradientShader matches Swift fallback when distributeEvenly is enabled")
    func gradientShaderDistributeEvenlyParity() throws {
        let provider = ColorGradient(
            colors: [.red, .green, .blue],
            colorSpace: .oklab,
            distributeEvenly: true,
            gamut: .sRGB
        )

        try assertShaderParity(for: provider, axis: .horizontal)
    }

    @Test("gradientShader matches Swift fallback for translucent colors")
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

    @Test("gradientShader matches Swift fallback in Display P3 gamut")
    func gradientShaderDisplayP3Parity() throws {
        let provider = ColorGradient(
            colors: [
                Color(.displayP3, red: 0.8, green: 0.3, blue: 0.2),
                Color(.displayP3, red: 0.2, green: 0.6, blue: 0.8),
            ],
            colorSpace: .oklch,
            gamut: .displayP3
        )

        try assertShaderParity(for: provider, axis: .horizontal)
    }

    // MARK: - spectrumShader parity

    @Test(
        "spectrumShader HSB matches Swift fallback across orientations",
        arguments: [Axis.horizontal, Axis.vertical]
    )
    func spectrumShaderHSBParity(axis: Axis) throws {
        let provider = Spectrum<HSB>(
            startHue: 0.0,
            endHue: 1.0,
            saturation: 0.85,
            brightness: 0.9,
            gamut: .sRGB
        )

        try assertShaderParity(for: provider, axis: axis)
    }

    @Test("spectrumShader HSB matches Swift fallback with multi-section monochrome endpoints")
    func spectrumShaderHSBMonochromeSectionsParity() throws {
        let provider = Spectrum<HSB>(
            startSections: [BlackSection(fraction: 0.15), WhiteSection(fraction: 0.15)],
            endSections: [WhiteSection(fraction: 0.15), BlackSection(fraction: 0.1)],
            startHue: 0.0,
            endHue: 1.0,
            gamut: .sRGB
        )

        try assertShaderParity(for: provider, axis: .horizontal)
    }

    @Test("spectrumShader HSB matches Swift fallback with simultaneous one-way and two-way bends")
    func spectrumShaderHSBBendsParity() throws {
        let provider = Spectrum<HSB>(
            startSections: [BlackSection(fraction: 0.1)],
            endSections: [WhiteSection(fraction: 0.1)],
            startHue: 0.0,
            endHue: 1.0,
            gamut: .sRGB,
            saturationBends: {
                OneWayBend(startHue: 0.0, endHue: 0.2, target: 0.4)
                TwoWayBend(startHue: 0.35, endHue: 0.65, target: 0.3)
            },
            brightnessBends: {
                TwoWayBend(startHue: 0.5, endHue: 0.8, target: 0.4)
                OneWayBend(startHue: 0.85, endHue: 1.0, target: 0.5)
            }
        )

        try assertShaderParity(for: provider, axis: .horizontal)
    }

    @Test("spectrumShader HSB matches Swift fallback for reversed hue range with bends")
    func spectrumShaderReversedHSBBendsParity() throws {
        let provider = Spectrum<HSB>(
            startHue: 0.9,
            endHue: 0.1,
            gamut: .sRGB,
            saturationBends: {
                OneWayBend(startHue: 0.5, endHue: 0.9, target: 0.25)
                OneWayBend(startHue: 0.5, endHue: 0.1, target: 0.35)
            }
        )

        try assertShaderParity(for: provider, axis: .horizontal)
    }

    @Test(
        "spectrumShader Oklch matches Swift fallback across gamuts and bends",
        arguments: [ColorGamut.sRGB, ColorGamut.displayP3]
    )
    func spectrumShaderOklchParity(gamut: ColorGamut) throws {
        let provider = Spectrum<Oklch>(
            startSections: [BlackSection(fraction: 0.12)],
            endSections: [WhiteSection(fraction: 0.12)],
            lightness: 0.65,
            chroma: 0.12,
            startHue: 0.0,
            endHue: 1.0,
            gamut: gamut,
            lightnessBends: {
                TwoWayBend(startHue: 0.2, endHue: 0.5, target: 0.8)
            },
            chromaBends: {
                OneWayBend(startHue: 0.0, endHue: 0.25, target: 0.05)
            }
        )

        try assertShaderParity(for: provider, axis: .horizontal)
    }

    // MARK: - Rendering & comparison helper

    private func assertShaderParity(
        for provider: some ColorProvider,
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
