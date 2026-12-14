import SwiftUI
import MoonbeamShared

/// The target RGB color gamut.
public enum ColorSliderGamut: Sendable, Hashable {
    /// Wide-gamut Display P3 color space.
    case displayP3

    /// Standard sRGB color space.
    case sRGB

    /// The corresponding SwiftUI `Color.RGBColorSpace`.
    internal var rgbColorSpace: Color.RGBColorSpace {
        switch self {
        case .displayP3: .displayP3
        case .sRGB: .sRGB
        }
    }

    /// The corresponding C/Metal `ColorGamutFlag` raw value.
    internal var shaderFlag: UInt32 {
        switch self {
        case .displayP3: ColorGamutDisplayP3.rawValue
        case .sRGB: ColorGamutSRGB.rawValue
        }
    }
}

/// Describes how a slider track renders.
public enum ColorSliderTrack: Sendable {
    /// Renders the track as discrete color blocks.
    case discrete([Color])

    /// Renders the track using a Metal shader.
    case shader(@Sendable (_ size: CGSize, _ isVertical: Bool) -> Shader)
}

/// Protocol shared by `ColorSpectrum`, `ColorGradient` and `HardEdgeColors`.
public protocol ColorSliderProvider: Sendable {

    /// The slider track.
    var colorTrack: ColorSliderTrack { get }

    /// A descriptive color name for VoiceOver at a normalized position (0.0 to
    /// 1.0).
    func accessibilityColorName(at position: Double) -> String?

    /// Resolves the calculated color at a normalized position (0.0 to 1.0)
    /// within a given environment.
    func color(at position: Double, in environment: EnvironmentValues) -> Color
}

public extension ColorSliderProvider {
    /// A default that returns `nil` to indicate the data source does not
    /// provide color names.
    func accessibilityColorName(at position: Double) -> String? { return nil }

    /// Resolves the calculated color at a normalized position (0.0 to 1.0).
    func color(at position: Double) -> Color {
        color(at: position, in: EnvironmentValues())
    }
}
