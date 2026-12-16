import SwiftUI

/// Global default metrics for color sliders.
public enum ColorSliderDefaults {
    /// Returns the default track thickness for a given control size.
    public static func trackThickness(for controlSize: ControlSize) -> CGFloat {
        switch controlSize {
        case .mini: return 12.0
        case .small: return 16.0
        case .regular: return 24.0
        case .large: return 32.0
        case .extraLarge: return 40.0
        @unknown default: return 24.0
        }
    }

    /// Returns the default floating color preview size for a given control
    /// size.
    public static func previewSize(for controlSize: ControlSize) -> CGFloat {
        switch controlSize {
        case .mini: return 32.0
        case .small: return 44.0
        case .regular: return 60.0
        case .large: return 80.0
        case .extraLarge: return 100.0
        @unknown default: return 60.0
        }
    }

    /// Returns the default edge-to-edge spacing between the slider's outer
    /// cross-axis edge and the floating color preview for a given control size.
    public static func previewSpacing(for controlSize: ControlSize) -> CGFloat {
        switch controlSize {
        case .mini: return 12.0
        case .small: return 14.0
        case .regular: return 16.0
        case .large: return 22.0
        case .extraLarge: return 28.0
        @unknown default: return 16.0
        }
    }

    /// The multiplier for calculating the corner radius of the floating color
    /// preview based on its size.
    internal static let previewCornerRadiusMultiplier: CGFloat = 0.225
    /// The default scale ratio of the floating color preview when hidden.
    internal static let previewHiddenScale: CGFloat = 0.25
    /// The scale applied to the thumb during an active drag interaction.
    internal static let thumbDragScale: CGFloat = 1.1
    /// The default normalized step for VoiceOver and keyboard adjustments.
    internal static let accessibilityStep: Double = 0.05

    /// The default line width applied to component strokes.
    public static let strokeLineWidth: CGFloat = 1.0
    /// The default animation used for internal slider transitions.
    internal static let animation: Animation = .snappy(duration: 0.25)
    /// Critically damped spring for settling the thumb.
    internal static let settleSpring = Spring(duration: 0.35, bounce: 0.0)
    /// Baseline normalized initial velocity passed to `settleSpring`.
    internal static let settleInitialVelocity: Double = 28.0
    /// Critically damped spring for releasing a thumb already compressed
    /// against an outer boundary.
    internal static let boundaryReleaseSpring = Spring(duration: 0.30, bounce: 0.0)
    /// Normalized initial velocity passed to `boundaryReleaseSpring`.
    internal static let boundaryReleaseInitialVelocity: Double = 42.0
    /// The multiplier applied to the thumb's main-axis thickness to compute
    /// asymptotic maximum displacement past an outer boundary.
    internal static let rubberBandLimitMultiplier: CGFloat = 1.0

    /// The default resistance coefficient controlling how quickly the thumb
    /// slows down past an outer boundary during rubber banding.
    internal static let rubberBandResistance: CGFloat = 0.55
    /// The asymptotic maximum fraction of the thumb's main-axis length that
    /// compresses against an outer boundary.
    public static let maximumSquashFraction: CGFloat = 0.16
    /// The minimum interactive touch target size in points.
    public static let minimumTouchTarget: CGFloat = 44.0
}
