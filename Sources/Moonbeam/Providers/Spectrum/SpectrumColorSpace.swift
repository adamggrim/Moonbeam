import SwiftUI
import MoonbeamShared

// MARK: - Enums and protocols

/// The color space used to generate the spectrum.
public enum SpectrumColorSpace: Sendable, Hashable {
    case hsb, oklch
}

/// A protocol defining a color space profile for a spectrum slider.
public protocol SpectrumColorSpaceProfile: Sendable {
    /// The color space used to generate the spectrum.
    static var colorSpace: SpectrumColorSpace { get }
    /// The descriptive name of the color space used for telemetry and
    /// validation.
    static var name: String { get }
}

/// The HSB (Hue, Saturation, Brightness) color space profile.
public enum HSB: SpectrumColorSpaceProfile {
    public static let colorSpace: SpectrumColorSpace = .hsb
    public static let name = "HSB"
}

/// The Oklch (Lightness, Chroma, Hue) color space profile.
public enum Oklch: SpectrumColorSpaceProfile {
    public static let colorSpace: SpectrumColorSpace = .oklch
    public static let name = "Oklch"
}

// MARK: - Generic base struct

/// A unified color provider for dynamically calculating spectrum colors.
public struct Spectrum<ColorSpace: SpectrumColorSpaceProfile>: ColorProvider, Equatable {
    let startSections: [MonochromeSection]
    let endSections: [MonochromeSection]
    let startHue: Double
    let endHue: Double
    let primaryValue: Double
    let secondaryValue: Double
    let primaryBends: [BendSection]
    let secondaryBends: [BendSection]
    private let configuration: SpectrumConfiguration

    /// The localized strings used to announce VoiceOver color descriptions.
    public let accessibilityStrings: SpectrumAccessibilityStrings

    /// The target RGB color gamut used to render the spectrum.
    public let gamut: ColorGamut

    /// The Metal shader and Swift fallback used to render the spectrum.
    public let colorSource: ColorSource

    public static func == (lhs: Self, rhs: Self) -> Bool {
        guard lhs.startHue == rhs.startHue,
              lhs.endHue == rhs.endHue,
              lhs.primaryValue == rhs.primaryValue,
              lhs.secondaryValue == rhs.secondaryValue,
              lhs.gamut == rhs.gamut,
              lhs.accessibilityStrings == rhs.accessibilityStrings,
              areMonochromeSectionsEqual(lhs.startSections, rhs.startSections),
              areMonochromeSectionsEqual(lhs.endSections, rhs.endSections),
              areBendSectionsEqual(lhs.primaryBends, rhs.primaryBends),
              areBendSectionsEqual(lhs.secondaryBends, rhs.secondaryBends)
        else {
            return false
        }
        return true
    }

    private static func areMonochromeSectionsEqual(
        _ lhs: [MonochromeSection],
        _ rhs: [MonochromeSection]
    ) -> Bool {
        guard lhs.count == rhs.count else { return false }
        for (left, right) in zip(lhs, rhs) {
            guard left.color == right.color,
                  left.fraction == right.fraction
            else {
                return false
            }
        }
        return true
    }

    private static func areBendSectionsEqual(
        _ lhs: [BendSection],
        _ rhs: [BendSection]
    ) -> Bool {
        guard lhs.count == rhs.count else { return false }
        for (left, right) in zip(lhs, rhs) {
            let leftType: Any.Type = type(of: left)
            let rightType: Any.Type = type(of: right)
            guard leftType == rightType,
                  left.startHue == right.startHue,
                  left.endHue == right.endHue,
                  left.targetValue == right.targetValue,
                  left.hueCount == right.hueCount
            else {
                return false
            }
        }
        return true
    }

    public func accessibilityColorName(for value: Double) -> String? {
        guard let comps = SpectrumGenerator.components(
            at: value,
            configuration: configuration
        ) else { return nil }

        return SpectrumNameResolver.name(
            hue: comps.hue,
            primary: comps.primary,
            secondary: comps.secondary,
            colorSpace: ColorSpace.colorSpace,
            strings: accessibilityStrings
        )
    }

    internal init(
        startSections: [MonochromeSection],
        endSections: [MonochromeSection],
        startHue: Double,
        endHue: Double,
        primaryValue: Double,
        secondaryValue: Double,
        primaryBends: [BendSection],
        secondaryBends: [BendSection],
        primaryName: String,
        secondaryName: String,
        gamut: ColorGamut,
        accessibilityStrings: SpectrumAccessibilityStrings = .shared
    ) {
        let validMonochromeSections = validateMonochromeSections(
            startSections: startSections,
            endSections: endSections,
            name: "\(ColorSpace.name) Monochrome"
        )
        let validPrimaryBends = validateBends(primaryBends, name: "\(ColorSpace.name) \(primaryName)")
        let validSecondaryBends = validateBends(secondaryBends, name: "\(ColorSpace.name) \(secondaryName)")

        self.startSections = validMonochromeSections.start
        self.endSections = validMonochromeSections.end
        self.startHue = startHue
        self.endHue = endHue
        self.primaryValue = primaryValue
        self.secondaryValue = secondaryValue
        self.primaryBends = validPrimaryBends
        self.secondaryBends = validSecondaryBends
        self.gamut = gamut
        self.accessibilityStrings = accessibilityStrings

        let configuration = SpectrumConfiguration(
            colorSpace: ColorSpace.colorSpace,
            gamut: gamut,
            startSections: validMonochromeSections.start,
            endSections: validMonochromeSections.end,
            startHue: startHue,
            endHue: endHue,
            primaryValue: primaryValue,
            secondaryValue: secondaryValue,
            primaryBends: validPrimaryBends,
            secondaryBends: validSecondaryBends
        )
        self.configuration = configuration

        let fallback: @Sendable (Double) -> Color = { position in
            SpectrumGenerator.color(
                at: position,
                configuration: configuration
            )
        }

        let shaderData = encodeSpectrumData(
            colorSpace: ColorSpace.colorSpace,
            gamut: gamut,
            startSections: validMonochromeSections.start,
            endSections: validMonochromeSections.end,
            startHue: startHue,
            endHue: endHue,
            primaryValue: primaryValue,
            secondaryValue: secondaryValue,
            primaryBendsCount: validPrimaryBends.count,
            secondaryBendsCount: validSecondaryBends.count
        )

        let endFraction = validMonochromeSections.end.reduce(0) { $0 + $1.fraction }
        let startSectionsData = encodeMonochromeSections(
            validMonochromeSections.start,
            startingAt: 0.0
        )
        let endSectionsData = encodeMonochromeSections(
            validMonochromeSections.end,
            startingAt: 1.0 - endFraction
        )

        let primaryBendsMapped = validPrimaryBends.map { ShaderBend(bend: $0) }
        let nonEmptyPrimaryBends = primaryBendsMapped.isEmpty ? [ShaderBend.empty] : primaryBendsMapped
        let primaryBendsData = nonEmptyPrimaryBends.withUnsafeBufferPointer { Data(buffer: $0) }

        let secondaryBendsMapped = validSecondaryBends.map { ShaderBend(bend: $0) }
        let nonEmptySecondaryBends = secondaryBendsMapped.isEmpty ? [ShaderBend.empty] : secondaryBendsMapped
        let secondaryBendsData = nonEmptySecondaryBends.withUnsafeBufferPointer { Data(buffer: $0) }

        self.colorSource = .shader(generator: { size, isVertical in
            ShaderLibrary.bundle(.module)
                .spectrumShader(
                    .float2(size.width, size.height),
                    .float(isVertical ? 1.0 : 0.0),
                    .data(shaderData),
                    .data(startSectionsData),
                    .data(endSectionsData),
                    .data(primaryBendsData),
                    .data(secondaryBendsData)
                )
        }, fallback: fallback)
    }
}

// MARK: - HSB initialization

public extension Spectrum where ColorSpace == HSB {
    /// Creates a dynamically generated spectrum based on the HSB (Hue,
    /// Saturation, Brightness) color space.
    ///
    /// - Parameters:
    ///   - startSections: Monochrome sections that fade into the beginning of
    ///     the hue spectrum.
    ///   - endSections: Monochrome sections that fade out of the end of the hue
    ///     spectrum.
    ///   - startHue: The starting hue in degrees normalized to 0.0 to 1.0
    ///     (e.g., 180° = 0.5).
    ///   - endHue: The ending hue in degrees normalized to 0.0 to 1.0 (e.g.,
    ///     360° = 1.0).
    ///   - saturation: The baseline saturation applied to the entire hue range
    ///     (0.0 to 1.0).
    ///   - brightness: The baseline brightness applied to the entire hue range
    ///     (0.0 to 1.0).
    ///   - gamut: The target RGB color gamut. Defaults to `.displayP3`.
    ///   - accessibilityStrings: Localized strings used for VoiceOver. Defaults
    ///     to strings resolved from `Bundle.main`.
    ///   - saturationBends: A result builder providing sections where the
    ///     baseline saturation increases or decreases to `targetValue`.
    ///   - brightnessBends: A result builder providing sections where the
    ///     baseline brightness increases or decreases to `targetValue`.
    init(
        startSections: [MonochromeSection] = [],
        endSections: [MonochromeSection] = [],
        startHue: Double = 0.0,
        endHue: Double = 1.0,
        saturation: Double = 1.0,
        brightness: Double = 1.0,
        gamut: ColorGamut = .displayP3,
        accessibilityStrings: SpectrumAccessibilityStrings = .shared,
        @BendSectionBuilder saturationBends: () -> [BendSection] = { [] },
        @BendSectionBuilder brightnessBends: () -> [BendSection] = { [] }
    ) {
        self.init(
            startSections: startSections,
            endSections: endSections,
            startHue: startHue,
            endHue: endHue,
            primaryValue: saturation,
            secondaryValue: brightness,
            primaryBends: saturationBends(),
            secondaryBends: brightnessBends(),
            primaryName: "Saturation",
            secondaryName: "Brightness",
            gamut: gamut,
            accessibilityStrings: accessibilityStrings
        )
    }
}

// MARK: - Oklch initialization

public extension Spectrum where ColorSpace == Oklch {
    /// Creates a dynamically generated spectrum based on the perceptually
    /// uniform Oklch color space.
    ///
    /// - Parameters:
    ///   - startSections: Monochrome sections that fade into the beginning of
    ///     the hue spectrum.
    ///   - endSections: Monochrome sections that fade out of the end of the hue
    ///     spectrum.
    ///   - lightness: The perceived brightness of the color. Standard range is
    ///     0.0 to 1.0. Defaults to 0.75.
    ///   - chroma: The intensity of the color. Range depends on the device
    ///     gamut, typically 0.0 to 0.4. Defaults to 0.15.
    ///   - startHue: The starting hue, normalized to 0.0 through 1.0.
    ///   - endHue: The ending hue, normalized to 0.0 through 1.0.
    ///   - gamut: The target RGB color gamut. Defaults to `.displayP3`.
    ///   - accessibilityStrings: Localized strings used for VoiceOver.
    ///     Defaults to strings resolved from `Bundle.main`.
    ///   - lightnessBends: Sections where the baseline lightness bends toward
    ///     `targetValue`.
    ///   - chromaBends: Sections where the baseline chroma bends toward
    ///     `targetValue`.
    init(
        startSections: [MonochromeSection] = [],
        endSections: [MonochromeSection] = [],
        lightness: Double = 0.75,
        chroma: Double = 0.15,
        startHue: Double = 0.0,
        endHue: Double = 1.0,
        gamut: ColorGamut = .displayP3,
        accessibilityStrings: SpectrumAccessibilityStrings = .shared,
        @BendSectionBuilder lightnessBends: () -> [BendSection] = { [] },
        @BendSectionBuilder chromaBends: () -> [BendSection] = { [] }
    ) {
        self.init(
            startSections: startSections,
            endSections: endSections,
            startHue: startHue,
            endHue: endHue,
            primaryValue: chroma,
            secondaryValue: lightness,
            primaryBends: chromaBends(),
            secondaryBends: lightnessBends(),
            primaryName: "Chroma",
            secondaryName: "Lightness",
            gamut: gamut,
            accessibilityStrings: accessibilityStrings
        )
    }
}
