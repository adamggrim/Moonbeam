import Foundation

public extension ColorSpectrum {
    /// A configuration object that allows host apps to override default VoiceOver
    /// translations.
    struct AccessibilityStrings: Sendable, Hashable {
        private static let missingTranslationSentinel = "\u{FFFF}_MOONBEAM_MISSING_"

        /// Default accessibility strings initialized once per process to avoid
        /// repeated bundle lookups.
        public static let `default` = AccessibilityStrings()

        /// Resolves a localized accessibility string from the specified bundle,
        /// falling back to `defaultValue` or `key` when no translation exists.
        internal static func localized(
            _ key: String,
            defaultValue: String? = nil,
            table: String? = nil,
            bundle: Bundle = .main
        ) -> String {
            let resolved = bundle.localizedString(
                forKey: key,
                value: missingTranslationSentinel,
                table: table
            )
            return resolved != missingTranslationSentinel ? resolved : (defaultValue ?? key)
        }

        /// The localized accessibility string for gray colors.
        public var gray: String
        /// The localized accessibility string for white colors.
        public var white: String
        /// The localized accessibility string for black colors.
        public var black: String

        /// The localized accessibility string for red colors.
        public var red: String
        /// The localized accessibility string for orange colors.
        public var orange: String
        /// The localized accessibility string for yellow colors.
        public var yellow: String
        /// The localized accessibility string for green colors.
        public var green: String
        /// The localized accessibility string for cyan colors.
        public var cyan: String
        /// The localized accessibility string for blue colors.
        public var blue: String
        /// The localized accessibility string for purple colors.
        public var purple: String
        /// The localized accessibility string for pink colors.
        public var pink: String

        /// The localized tone modifier for light colors.
        public var light: String?
        /// The localized tone modifier for dark colors.
        public var dark: String?
        /// The localized tone modifier for bright colors.
        public var bright: String?
        /// The localized tone modifier for dull colors.
        public var dull: String?

        /// The format string that combines tone modifiers with base color names.
        public var format: String

        /// Initializes a new set of localized accessibility strings.
        ///
        /// - Parameters:
        ///   - bundle: The bundle searched first for localized keys. Defaults to
        ///     `Bundle.main`.
        ///   - table: An optional `.strings` or `.xcstrings` table name.
        public init(bundle: Bundle = .main, table: String? = nil) {
            self.gray = Self.localized("moonbeam.color.gray", defaultValue: "gray", table: table, bundle: bundle)
            self.white = Self.localized("moonbeam.color.white", defaultValue: "white", table: table, bundle: bundle)
            self.black = Self.localized("moonbeam.color.black", defaultValue: "black", table: table, bundle: bundle)

            self.red = Self.localized("moonbeam.color.red", defaultValue: "red", table: table, bundle: bundle)
            self.orange = Self.localized("moonbeam.color.orange", defaultValue: "orange", table: table, bundle: bundle)
            self.yellow = Self.localized("moonbeam.color.yellow", defaultValue: "yellow", table: table, bundle: bundle)
            self.green = Self.localized("moonbeam.color.green", defaultValue: "green", table: table, bundle: bundle)
            self.cyan = Self.localized("moonbeam.color.cyan", defaultValue: "cyan", table: table, bundle: bundle)
            self.blue = Self.localized("moonbeam.color.blue", defaultValue: "blue", table: table, bundle: bundle)
            self.purple = Self.localized("moonbeam.color.purple", defaultValue: "purple", table: table, bundle: bundle)
            self.pink = Self.localized("moonbeam.color.pink", defaultValue: "pink", table: table, bundle: bundle)

            self.light = Self.localized("moonbeam.tone.light", defaultValue: "light", table: table, bundle: bundle)
            self.dark = Self.localized("moonbeam.tone.dark", defaultValue: "dark", table: table, bundle: bundle)
            self.bright = Self.localized("moonbeam.tone.bright", defaultValue: "bright", table: table, bundle: bundle)
            self.dull = Self.localized("moonbeam.tone.dull", defaultValue: "dull", table: table, bundle: bundle)

            self.format = Self.localized(
                "moonbeam.format.color_name",
                defaultValue: "%1$@ %2$@",
                table: table,
                bundle: bundle
            )
        }
    }
}

/// Thresholds for VoiceOver color descriptions.
internal enum ColorThresholds {
    /// Thresholds for HSB spectrum sliders.
    ///
    /// Manually calibrated because HSB is not perceptually uniform.
    enum HSB {
        static let grayMaxSaturation = 0.05
        static let whiteMinBrightness = 0.85
        static let blackMaxBrightness = 0.15

        static let lightMinBrightness = 0.8
        static let lightMaxSaturation = 0.5
        static let darkMaxBrightness = 0.3

        static let brightMinSaturation = 0.8
        static let dullMaxSaturation = 0.35
    }

    /// Thresholds for Oklch spectrum sliders.
    enum Oklch {
        static let grayMaxChroma = 0.02
        static let whiteMinLightness = 0.85
        static let blackMaxLightness = 0.15

        static let lightMinLightness = 0.8
        static let lightMaxChroma = 0.1
        static let darkMaxLightness = 0.35

        static let brightMinChroma = 0.15
        static let dullMaxChroma = 0.06
    }
}

internal enum HueDegrees {
    enum HSB {
        static let redEnd = 25.0
        static let orangeEnd = 60.0
        static let yellowEnd = 110.0
        static let greenEnd = 160.0
        static let cyanEnd = 210.0
        static let blueEnd = 280.0
        static let purpleEnd = 330.0
    }

    enum Oklch {
        static let redEnd = 45.0
        static let orangeEnd = 85.0
        static let yellowEnd = 122.0
        static let greenEnd = 175.0
        static let cyanEnd = 225.0
        static let blueEnd = 285.0
        static let purpleEnd = 325.0
    }
}

/// Mapping utility that returns color names based on hue and intensity values.
internal struct SpectrumNameResolver {
    static func name(
        hue: Double,
        primary: Double,
        secondary: Double,
        colorSpace: ColorSpectrum.ColorSpace,
        strings: ColorSpectrum.AccessibilityStrings
    ) -> String {
        let h = hue.truncatingRemainder(dividingBy: 1.0)
        let degrees = (h < 0 ? h + 1.0 : h) * 360.0

        let isGray: Bool
        let isWhite: Bool
        let isBlack: Bool

        let isLight: Bool
        let isDark: Bool
        let isBright: Bool
        let isDull: Bool

        if colorSpace == .oklch {
            isGray = primary < ColorThresholds.Oklch.grayMaxChroma
            isWhite = secondary > ColorThresholds.Oklch.whiteMinLightness
            isBlack = secondary < ColorThresholds.Oklch.blackMaxLightness

            isLight = secondary > ColorThresholds.Oklch.lightMinLightness
                && primary < ColorThresholds.Oklch.lightMaxChroma
            isDark = secondary < ColorThresholds.Oklch.darkMaxLightness

            isBright = primary > ColorThresholds.Oklch.brightMinChroma
            isDull = primary < ColorThresholds.Oklch.dullMaxChroma && !isGray
        } else {
            isGray = primary < ColorThresholds.HSB.grayMaxSaturation
            isWhite = secondary > ColorThresholds.HSB.whiteMinBrightness
            isBlack = secondary < ColorThresholds.HSB.blackMaxBrightness

            isLight = secondary > ColorThresholds.HSB.lightMinBrightness
                && primary < ColorThresholds.HSB.lightMaxSaturation
            isDark = secondary < ColorThresholds.HSB.darkMaxBrightness

            isBright = primary > ColorThresholds.HSB.brightMinSaturation
            isDull = primary < ColorThresholds.HSB.dullMaxSaturation && !isGray
        }

        if isBlack { return strings.black }
        if isGray {
            if isWhite { return strings.white }
            return strings.gray
        }

        let baseHueName: String
        switch colorSpace {
        case .hsb:
            switch degrees {
            case 0..<HueDegrees.HSB.redEnd: baseHueName = strings.red
            case HueDegrees.HSB.redEnd..<HueDegrees.HSB.orangeEnd: baseHueName = strings.orange
            case HueDegrees.HSB.orangeEnd..<HueDegrees.HSB.yellowEnd: baseHueName = strings.yellow
            case HueDegrees.HSB.yellowEnd..<HueDegrees.HSB.greenEnd: baseHueName = strings.green
            case HueDegrees.HSB.greenEnd..<HueDegrees.HSB.cyanEnd: baseHueName = strings.cyan
            case HueDegrees.HSB.cyanEnd..<HueDegrees.HSB.blueEnd: baseHueName = strings.blue
            case HueDegrees.HSB.blueEnd..<HueDegrees.HSB.purpleEnd: baseHueName = strings.purple
            default: baseHueName = strings.pink
            }

        case .oklch:
            switch degrees {
            case 0..<HueDegrees.Oklch.redEnd: baseHueName = strings.red
            case HueDegrees.Oklch.redEnd..<HueDegrees.Oklch.orangeEnd: baseHueName = strings.orange
            case HueDegrees.Oklch.orangeEnd..<HueDegrees.Oklch.yellowEnd: baseHueName = strings.yellow
            case HueDegrees.Oklch.yellowEnd..<HueDegrees.Oklch.greenEnd: baseHueName = strings.green
            case HueDegrees.Oklch.greenEnd..<HueDegrees.Oklch.cyanEnd: baseHueName = strings.cyan
            case HueDegrees.Oklch.cyanEnd..<HueDegrees.Oklch.blueEnd: baseHueName = strings.blue
            case HueDegrees.Oklch.blueEnd..<HueDegrees.Oklch.purpleEnd: baseHueName = strings.purple
            default: baseHueName = strings.pink
            }
        }

        let toneModifierName: String? = {
            if isLight { return strings.light }
            if isDark { return strings.dark }
            if isBright { return strings.bright }
            if isDull { return strings.dull }
            return nil
        }()

        if let toneModifierName, !toneModifierName.isEmpty {
            return String(format: strings.format, toneModifierName, baseHueName)
        }
        return baseHueName
    }
}
