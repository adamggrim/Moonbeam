import Foundation

public extension ColorSpectrum {
    /// Represents the lightest and darkest endpoints of a spectrum.
    enum MonochromeColor: Sendable, Hashable {
        case black, white
    }

    /// A section of a spectrum that fades to or from black or white.
    struct MonochromeSection: Sendable, Hashable {
        /// The default proportionate width of a monochrome section (1/6th of the
        /// entire slider).
        public static let defaultFraction: Double = 1.0 / 6.0

        /// A spectrum section that starts or ends with black.
        public static let black = Self(color: .black)

        /// A spectrum section that starts or ends with white.
        public static let white = Self(color: .white)

        /// Whether this section fades to or from `.black` or `.white`.
        public let color: MonochromeColor

        /// The proportion of the total slider track the section occupies.
        public let fraction: Double

        /// Initializes a monochrome section.
        public init(color: MonochromeColor, fraction: Double = Self.defaultFraction) {
            self.color = color
            self.fraction = fraction
        }

        /// Creates a spectrum section that starts or ends with black.
        public static func black(fraction: Double) -> Self {
            Self(color: .black, fraction: fraction)
        }

        /// Creates a spectrum section that starts or ends with white.
        public static func white(fraction: Double) -> Self {
            Self(color: .white, fraction: fraction)
        }
    }
}
