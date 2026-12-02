import Foundation

/// A protocol for a section of the color slider with special conditions for
/// saturation, brightness, lightness or chroma.
public protocol BendSection: Sendable {
    /// The starting hue of the bend section, normalized from 0.0 to 1.0.
    var startHue: Double { get }
    /// The ending hue of the bend section, normalized from 0.0 to 1.0.
    var endHue: Double { get }
    /// The saturation, brightness, lightness or chroma value where the bend
    /// peaks.
    var targetValue: Double { get }
    /// The difference between the start and end hues.
    var hueCount: Double { get }
}

public extension BendSection {
    /// Helper to calculate the linear distance between two hues along the
    /// slider track.
    ///
    /// - Parameters:
    ///   - start: The starting hue.
    ///   - end: The ending hue.
    /// - Returns: The linear span between the two hues.
    static func calculateHueCount(start: Double, end: Double) -> Double {
        abs(end - start)
    }
}

/// A result builder used to construct an array of `BendSection` components.
@resultBuilder
public struct BendSectionBuilder {
    public static func buildBlock(_ components: BendSection...) -> [BendSection] { return Array(components) }
    public static func buildOptional(_ component: [BendSection]?) -> [BendSection] { return component ?? [] }
    public static func buildEither(first component: [BendSection]) -> [BendSection] { return component }
    public static func buildEither(second component: [BendSection]) -> [BendSection] { return component }
}

/// A bend section that fades into the start or end of a color slider.
public struct OneWayBend: BendSection, Hashable {
    /// The starting hue of the bend section, normalized from 0.0 to 1.0.
    public let startHue: Double
    /// The ending hue of the bend section, normalized from 0.0 to 1.0.
    public let endHue: Double
    /// The saturation, brightness, lightness or chroma value where the
    /// bend peaks.
    public let targetValue: Double
    /// The difference between the start and end hues.
    public let hueCount: Double

    /// Initializes a bend section.
    ///
    /// - Parameters:
    ///   - startHue: The starting hue of the bend section.
    ///   - endHue: The ending hue of the bend section.
    ///   - target: The saturation, brightness, lightness or chroma value where
    ///     the bend peaks.
    public init(startHue: Double, endHue: Double, target: Double) {
        self.startHue = startHue
        self.endHue = endHue
        self.targetValue = target
        self.hueCount = Self.calculateHueCount(start: startHue, end: endHue)
    }
}

/// A bend section that occurs in the middle of a color slider.
public struct TwoWayBend: BendSection, Hashable {
    /// The starting hue of the bend section, normalized from 0.0 to 1.0.
    public let startHue: Double
    /// The ending hue of the bend section, normalized from 0.0 to 1.0.
    public let endHue: Double
    /// The saturation, brightness, lightness or chroma value where the bend
    /// peaks.
    public let targetValue: Double
    /// The difference between the start and end hues.
    public let hueCount: Double

    /// Initializes a bend section.
    ///
    /// - Parameters:
    ///   - startHue: The starting hue of the bend section.
    ///   - endHue: The ending hue of the bend section.
    ///   - target: The saturation, brightness, lightness or chroma value where
    ///     the bend peaks.
    public init(startHue: Double, endHue: Double, target: Double) {
        self.startHue = startHue
        self.endHue = endHue
        self.targetValue = target
        self.hueCount = Self.calculateHueCount(start: startHue, end: endHue)
    }
}
