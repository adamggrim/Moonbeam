import CoreGraphics
import SwiftUI
import Testing
@testable import Moonbeam

struct PixelRGBA: Sendable {
    let r: Double
    let g: Double
    let b: Double
    let a: Double

    var chroma: Double {
        max(r, max(g, b)) - min(r, min(g, b))
    }
}

struct RenderedSRGBImage: Sendable {
    let bytes: [UInt8]
    let width: Int
    let height: Int

    var pixels: [PixelRGBA] {
        var result: [PixelRGBA] = []
        result.reserveCapacity(width * height)
        for i in stride(from: 0, to: bytes.count, by: 4) {
            result.append(
                PixelRGBA(
                    r: Double(bytes[i]) / 255.0,
                    g: Double(bytes[i + 1]) / 255.0,
                    b: Double(bytes[i + 2]) / 255.0,
                    a: Double(bytes[i + 3]) / 255.0
                )
            )
        }
        return result
    }

    func pixel(x: Int, y: Int) -> PixelRGBA {
        let offset = ((y * width) + x) * 4
        return PixelRGBA(
            r: Double(bytes[offset]) / 255.0,
            g: Double(bytes[offset + 1]) / 255.0,
            b: Double(bytes[offset + 2]) / 255.0,
            a: Double(bytes[offset + 3]) / 255.0
        )
    }
}

@MainActor
func renderSRGB<V: View>(
    of view: V,
    isOpaque: Bool,
    sourceLocation: SourceLocation = #_sourceLocation
) throws -> RenderedSRGBImage {
    let renderer = ImageRenderer(content: view)
    renderer.scale = 1.0
    renderer.isOpaque = isOpaque
    renderer.colorMode = .nonLinear

    let cgImage = try #require(
        renderer.cgImage,
        "ImageRenderer failed to rasterize view.",
        sourceLocation: sourceLocation
    )
    let width = cgImage.width
    let height = cgImage.height
    let bytesPerRow = width * 4
    var rawBytes = [UInt8](repeating: 0, count: bytesPerRow * height)

    let colorSpace = try #require(
        CGColorSpace(name: CGColorSpace.sRGB),
        sourceLocation: sourceLocation
    )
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

    try #require(
        drew,
        "Failed to draw CGImage into sRGB bitmap context.",
        sourceLocation: sourceLocation
    )

    return RenderedSRGBImage(bytes: rawBytes, width: width, height: height)
}

extension Color {
    func exceedsSRGB(in environment: EnvironmentValues = EnvironmentValues()) -> Bool {
        let resolved = resolve(in: environment)
        return [resolved.red, resolved.green, resolved.blue].contains { $0 < 0.0 || $0 > 1.0 }
    }

    func isWithinSRGB(in environment: EnvironmentValues = EnvironmentValues()) -> Bool {
        let resolved = resolve(in: environment)
        return [resolved.red, resolved.green, resolved.blue].allSatisfy { (0.0...1.0).contains($0) }
    }

    func oklabChroma(in environment: EnvironmentValues = EnvironmentValues()) -> CGFloat {
        let lab = ColorSpaceConverter.colorToOklab(self, in: environment)
        return hypot(lab.a, lab.b)
    }
}
