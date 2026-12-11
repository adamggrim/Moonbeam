import Foundation
import SwiftUI

import MoonbeamShared

/// Color provider for calculating gradient colors on demand.
public struct ColorGradient: ColorSliderProvider, Equatable {
    /// The color space for interpolating between gradient colors.
    public enum ColorSpace: Sendable, Hashable {
        case rgb, oklab, oklch
    }

    /// The sequence of colors making up the gradient.
    public let colors: [Color]

    /// The color space for interpolating between colors.
    public let colorSpace: ColorSpace

    /// The target RGB color gamut.
    public let gamut: ColorSliderGamut

    /// The Metal shader that renders the gradient.
    public let colorTrack: ColorSliderTrack

    /// A flag indicating whether to inset the interpolation bounds so all colors
    /// occupy equal visual widths.
    public let distributesEvenly: Bool

    /// The starting color of the gradient (computed for backward compatibility).
    public var startColor: Color { colors.first ?? .clear }

    /// The ending color of the gradient (computed for backward compatibility).
    public var endColor: Color { colors.last ?? .clear }

    /// Initializes a gradient color provider with multiple colors.
    ///
    /// - Parameters:
    ///   - colors: An array of colors to transition through sequentially.
    ///   - colorSpace: The color space for interpolating between the colors.
    ///   - distributesEvenly: If `true`, maps the slider track so that all
    ///     colors occupy an equal width.
    ///   - gamut: The target RGB color gamut. Defaults to `.displayP3`.
    public init(
        colors: [Color],
        colorSpace: ColorSpace = .rgb,
        distributesEvenly: Bool = false,
        gamut: ColorSliderGamut = .displayP3
    ) {
        let shaderColors: [Color]
        if colors.isEmpty {
            MoonbeamTelemetry.reportNonFatalError(
                "Moonbeam: ColorGradient requires at least two colors. Falling back to a clear track."
            )
            shaderColors = [.clear, .clear]
        } else if colors.count == 1 {
            MoonbeamTelemetry.reportNonFatalError(
                "Moonbeam: ColorGradient requires at least two colors. Duplicating the single color to render a solid "
                + "track."
            )
            shaderColors = [colors[0], colors[0]]
        } else {
            shaderColors = colors
        }

        self.colors = colors
        self.colorSpace = colorSpace
        self.distributesEvenly = distributesEvenly
        self.gamut = gamut

        self.colorTrack = .shader { size, isVertical in
            let spaceFlag: Float
            switch colorSpace {
            case .oklch: spaceFlag = Float(ColorSpaceOklch.rawValue)
            case .oklab: spaceFlag = Float(ColorSpaceOklab.rawValue)
            default:     spaceFlag = Float(ColorSpaceRGB.rawValue)
            }
            var shader = ShaderLibrary.bundle(.module).gradientShader(
                .float2(size.width, size.height),
                .colorArray(shaderColors),
                .float(isVertical ? 1.0 : 0.0),
                .float(spaceFlag),
                .float(distributesEvenly ? 1.0 : 0.0),
                .float(Float(gamut.shaderFlag))
            )
            shader.dithersColor = true
            return shader
        }
    }

    public static func == (lhs: ColorGradient, rhs: ColorGradient) -> Bool {
        lhs.colors == rhs.colors
            && lhs.colorSpace == rhs.colorSpace
            && lhs.gamut == rhs.gamut
            && lhs.distributesEvenly == rhs.distributesEvenly
    }

    public func color(at position: Double, in environment: EnvironmentValues) -> Color {
        Self.interpolatedColor(
            at: position,
            colors: colors,
            colorSpace: colorSpace,
            distributesEvenly: distributesEvenly,
            gamut: gamut,
            in: environment
        )
    }

    private static func interpolatedColor(
        at position: Double,
        colors: [Color],
        colorSpace: ColorSpace,
        distributesEvenly: Bool,
        gamut: ColorSliderGamut,
        in environment: EnvironmentValues
    ) -> Color {
        guard let first = colors.first else { return .clear }
        guard colors.count >= 2 else {
            return gamut == .sRGB
                ? ColorSpaceConverter.clampToSRGB(first, in: environment)
                : first
        }

        var adjustedPosition = ColorSliderLayout.clampedValue(position)
        if distributesEvenly {
            let inset = 0.5 / Double(colors.count)
            adjustedPosition = min(max(adjustedPosition, inset), 1.0 - inset)
            adjustedPosition = (adjustedPosition - inset) / (1.0 - 2.0 * inset)
        }

        let step = 1.0 / Double(colors.count - 1)
        let scaledPosition = adjustedPosition / step
        let index = min(Int(scaledPosition), colors.count - 2)
        let localRatio = scaledPosition - Double(index)

        let start = colors[index]
        let end = colors[index + 1]

        switch colorSpace {
        case .rgb:
            let mixed = start.mix(with: end, by: localRatio, in: .device)
            return gamut == .sRGB
                ? ColorSpaceConverter.clampToSRGB(mixed, in: environment)
                : mixed
        case .oklab:
            return ColorSpaceConverter.interpolateOklab(
                from: start,
                to: end,
                at: localRatio,
                gamut: gamut,
                in: environment
            )
        case .oklch:
            return ColorSpaceConverter.interpolateOklch(
                from: start,
                to: end,
                at: localRatio,
                gamut: gamut,
                in: environment
            )
        }
    }
}

public extension ColorSliderProvider where Self == ColorGradient {
    /// Creates a gradient color provider transitioning between the supplied
    /// colors.
    static func gradient(
        _ colors: [Color],
        colorSpace: ColorGradient.ColorSpace = .rgb,
        distributesEvenly: Bool = false,
        gamut: ColorSliderGamut = .displayP3
    ) -> ColorGradient {
        ColorGradient(
            colors: colors,
            colorSpace: colorSpace,
            distributesEvenly: distributesEvenly,
            gamut: gamut
        )
    }
}
