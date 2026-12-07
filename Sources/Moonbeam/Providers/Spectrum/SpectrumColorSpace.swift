import SwiftUI
import MoonbeamShared

// MARK: - Enums and protocols

/// The color space used to generate the spectrum.
public enum SpectrumColorSpace: Sendable, Hashable {
    case hsb, oklch

    internal var displayName: String {
        switch self {
        case .hsb: "HSB"
        case .oklch: "Oklch"
        }
    }
}

/// A color provider for dynamically calculating HSB or Oklch spectrum colors.
public struct Spectrum: ColorProvider, Equatable {
    private let configuration: SpectrumConfiguration

    /// The color space used to generate the spectrum.
    public var colorSpace: SpectrumColorSpace { configuration.colorSpace }

    /// The target RGB color gamut used to render the spectrum.
    public var gamut: ColorGamut { configuration.gamut }

    /// The localized strings used to announce VoiceOver color descriptions.
    public let accessibilityStrings: SpectrumAccessibilityStrings

    /// The Metal shader used to render the spectrum.
    public let colorTrack: ColorTrack

    public static func == (lhs: Spectrum, rhs: Spectrum) -> Bool {
        lhs.configuration == rhs.configuration
            && lhs.accessibilityStrings == rhs.accessibilityStrings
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
            colorSpace: configuration.colorSpace,
            strings: accessibilityStrings
        )
    }

    internal init(
        colorSpace: SpectrumColorSpace,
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
            name: "\(colorSpace.displayName) Monochrome"
        )
        let validPrimaryBends = validateBends(primaryBends, name: "\(colorSpace.displayName) \(primaryName)")
        let validSecondaryBends = validateBends(secondaryBends, name: "\(colorSpace.displayName) \(secondaryName)")

        let configuration = SpectrumConfiguration(
            colorSpace: colorSpace,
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
        self.accessibilityStrings = accessibilityStrings

        let shaderData = encodeSpectrumData(
            colorSpace: colorSpace,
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

        self.colorTrack = .shader { size, isVertical in
            var shader = ShaderLibrary.bundle(.module)
                .spectrumShader(
                    .float2(size.width, size.height),
                    .float(isVertical ? 1.0 : 0.0),
                    .data(shaderData),
                    .data(startSectionsData),
                    .data(endSectionsData),
                    .data(primaryBendsData),
                    .data(secondaryBendsData)
                )
            shader.dithersColor = true
            return shader
        }
    }

    public func color(at position: Double, in environment: EnvironmentValues) -> Color {
        SpectrumGenerator.color(
            at: position,
            configuration: configuration
        )
    }

    /// Creates a dynamically generated spectrum based on the HSB (Hue,
    /// Saturation, Brightness) color space.
    public static func hsb(
        startSections: [MonochromeSection] = [],
        endSections: [MonochromeSection] = [],
        startHue: Double = 0.0,
        endHue: Double = 1.0,
        saturation: Double = 1.0,
        brightness: Double = 1.0,
        gamut: ColorGamut = .displayP3,
        accessibilityStrings: SpectrumAccessibilityStrings = .shared,
        saturationBends: [BendSection] = [],
        brightnessBends: [BendSection] = []
    ) -> Spectrum {
        Spectrum(
            colorSpace: .hsb,
            startSections: startSections,
            endSections: endSections,
            startHue: startHue,
            endHue: endHue,
            primaryValue: saturation,
            secondaryValue: brightness,
            primaryBends: saturationBends,
            secondaryBends: brightnessBends,
            primaryName: "Saturation",
            secondaryName: "Brightness",
            gamut: gamut,
            accessibilityStrings: accessibilityStrings
        )
    }

    /// Creates a dynamically generated spectrum based on the perceptually
    /// uniform Oklch color space.
    public static func oklch(
        startSections: [MonochromeSection] = [],
        endSections: [MonochromeSection] = [],
        lightness: Double = 0.75,
        chroma: Double = 0.15,
        startHue: Double = 0.0,
        endHue: Double = 1.0,
        gamut: ColorGamut = .displayP3,
        accessibilityStrings: SpectrumAccessibilityStrings = .shared,
        lightnessBends: [BendSection] = [],
        chromaBends: [BendSection] = []
    ) -> Spectrum {
        Spectrum(
            colorSpace: .oklch,
            startSections: startSections,
            endSections: endSections,
            startHue: startHue,
            endHue: endHue,
            primaryValue: chroma,
            secondaryValue: lightness,
            primaryBends: chromaBends,
            secondaryBends: lightnessBends,
            primaryName: "Chroma",
            secondaryName: "Lightness",
            gamut: gamut,
            accessibilityStrings: accessibilityStrings
        )
    }
}
