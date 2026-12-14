import Foundation
import SwiftUI

/// Color provider for a slider with discrete color blocks.
///
/// Supports explicit and implicit hard-edge sliders:
/// 1. **Explicit**: Initialize the slider using a custom array of `Color`
///   objects.
/// 2. **Implicit**: Apply the `.hardEdge(into:)` modifier to convert a
///   `ColorSpectrum.hsb`, `ColorSpectrum.oklch` or `ColorGradient` into
///   discrete color blocks sampled from the center of each block.
public struct HardEdgeColors: ColorSliderProvider, Equatable {
    /// The sequence of colors that make up the discrete blocks on the slider.
    public let colors: [Color]

    /// The color array for rendering the track as discrete blocks.
    public let colorTrack: ColorSliderTrack

    private let accessibilityColorNames: [String?]

    public static func == (lhs: HardEdgeColors, rhs: HardEdgeColors) -> Bool {
        lhs.colors == rhs.colors
            && lhs.accessibilityColorNames == rhs.accessibilityColorNames
    }

    /// Creates a hard-edge slider model using a discrete array of colors.
    ///
    /// - Parameter colors: The sequence of colors constituting the discrete
    ///   blocks.
    public init(colors: [Color]) {
        self.colors = colors
        self.colorTrack = .discrete(colors)
        self.accessibilityColorNames = []
    }

    internal init(colors: [Color], accessibilityColorNames: [String?]) {
        self.colors = colors
        self.colorTrack = .discrete(colors)
        self.accessibilityColorNames = accessibilityColorNames
    }

    public func accessibilityColorName(at position: Double) -> String? {
        guard !colors.isEmpty, accessibilityColorNames.count == colors.count else { return nil }
        let clampedRatio = ColorSliderLayout.clampedValue(position)
        let calculatedIndex = Int(Double(colors.count) * clampedRatio)
        let clampedIndex = max(0, min(colors.count - 1, calculatedIndex))
        return accessibilityColorNames[clampedIndex]
    }

    public func color(at position: Double, in environment: EnvironmentValues) -> Color {
        guard !colors.isEmpty else { return .clear }
        let clampedRatio = ColorSliderLayout.clampedValue(position)
        let calculatedIndex = Int(Double(colors.count) * clampedRatio)
        let clampedIndex = max(0, min(colors.count - 1, calculatedIndex))
        return colors[clampedIndex]
    }
}

public extension ColorSliderProvider where Self == HardEdgeColors {
    /// Creates a hard-edge color provider from a discrete array of colors.
    static func hardEdge(_ colors: [Color]) -> HardEdgeColors {
        HardEdgeColors(colors: colors)
    }
}

public extension ColorSliderProvider {
    /// Converts a continuous color slider into a hard-edge slider with discrete
    /// color blocks.
    ///
    /// - Parameters:
    ///   - steps: The number of discrete color blocks to generate.
    ///   - environment: The environment for resolving dynamic colors.
    ///     Defaults to `EnvironmentValues()`.
    /// - Returns: A `HardEdgeColors` provider containing the sampled colors.
    func hardEdge(
        into steps: Int,
        in environment: EnvironmentValues = EnvironmentValues()
    ) -> HardEdgeColors {
        guard steps > 1 else {
            MoonbeamTelemetry.reportNonFatalError(
                "Moonbeam: hardEdge(into:) requires at least 2 steps (received \(steps)). Returning an empty color array."
            )
            return HardEdgeColors(colors: [])
        }

        switch self.colorTrack {
        case .discrete(let colors):
            if let existing = self as? HardEdgeColors {
                return existing
            }
            let sampledNames = colors.indices.map { i in
                let position = (Double(i) + 0.5) / Double(colors.count)
                return self.accessibilityColorName(at: position)
            }
            return HardEdgeColors(colors: colors, accessibilityColorNames: sampledNames)

        case .shader:
            var generatedColors: [Color] = []
            var sampledNames: [String?] = []
            generatedColors.reserveCapacity(steps)
            sampledNames.reserveCapacity(steps)

            for i in 0..<steps {
                // Sample from the center of the discrete color block's
                // position.
                let position = (Double(i) + 0.5) / Double(steps)
                generatedColors.append(self.color(at: position, in: environment))
                sampledNames.append(self.accessibilityColorName(at: position))
            }
            return HardEdgeColors(colors: generatedColors, accessibilityColorNames: sampledNames)
        }
    }
}
