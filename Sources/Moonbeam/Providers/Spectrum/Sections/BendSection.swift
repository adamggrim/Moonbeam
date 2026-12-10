import Foundation

public extension ColorSpectrum {
    /// A section of a spectrum where saturation, brightness, lightness or chroma
    /// bends toward a target value across a hue range.
    struct BendSection: Sendable, Hashable {
        /// The easing profile of a bend section.
        internal enum Kind: Sendable, Hashable {
            /// Fades smoothly from or into the start or end edge of a spectrum.
            case oneWay
            /// Peaks in the middle of a hue range and returns to the baseline.
            case twoWay
        }

        /// The easing profile of the bend section.
        internal let kind: Kind
        /// The starting hue of the bend section, normalized from 0.0 to 1.0.
        public let startHue: Double
        /// The ending hue of the bend section, normalized from 0.0 to 1.0.
        public let endHue: Double
        /// The saturation, brightness, lightness or chroma value where the bend
        /// peaks.
        public let targetValue: Double

        /// The linear span between the start and end hues.
        public var hueCount: Double {
            abs(endHue - startHue)
        }

        /// Initializes a bend section.
        internal init(kind: Kind, startHue: Double, endHue: Double, target: Double) {
            self.kind = kind
            self.startHue = startHue
            self.endHue = endHue
            self.targetValue = target
        }

        /// Creates a bend section that fades into the start or end of a spectrum.
        public static func oneWay(startHue: Double, endHue: Double, target: Double) -> Self {
            Self(kind: .oneWay, startHue: startHue, endHue: endHue, target: target)
        }

        /// Creates a bend section that peaks in the middle of a hue range.
        public static func twoWay(startHue: Double, endHue: Double, target: Double) -> Self {
            Self(kind: .twoWay, startHue: startHue, endHue: endHue, target: target)
        }
    }
}
