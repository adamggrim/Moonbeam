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

    /// The multiplier used to calculate the corner radius of the preview based
    /// on its size.
    public static let cornerRadiusMultiplier: CGFloat = 0.225
    /// The default scale ratio of the floating color preview when hidden.
    public static let previewHiddenScale: CGFloat = 0.25
    /// The scale applied to the thumb during an active drag interaction.
    public static let thumbDragScale: CGFloat = 1.1
    /// The default percentage step for VoiceOver adjustments.
    public static let accessibilityStepPercentage: Double = 0.05

    /// The default blur radius applied to component shadows.
    public static let shadowRadius: CGFloat = 5.0
    /// The default horizontal offset applied to component shadows.
    public static let shadowX: CGFloat = 0.0
    /// The default vertical offset applied to component shadows.
    public static let shadowY: CGFloat = 0.0
    /// The default opacity applied to component shadows.
    public static let shadowOpacity: Double = 0.33

    /// The default line width applied to component strokes.
    public static let strokeLineWidth: CGFloat = 1.0
    /// The default animation used for internal slider transitions.
    internal static let animation: Animation = .snappy(duration: 0.25)
    /// The spring driving thumb settling, proportionate interior overshoot and
    /// boundary-wall squash with sub-pixel pullback.
    internal static let settleSpring = Spring(duration: 0.35, bounce: 0.28)
    /// The critically damped spring used when releasing a thumb already
    /// compressed against a track boundary.
    internal static let boundaryReleaseSpring = Spring(duration: 0.3, bounce: 0.0)
    /// The maximum absolute normalized initial velocity passed to the
    /// drag-release spring.
    internal static let maxReleaseInitialVelocity: Double = 5.0
    /// The divisor (in points per second) used to normalize release velocity
    /// for scale-down bounce when positional travel is negligible.
    internal static let releaseVelocityScaleDistance: CGFloat = 400.0
    /// Returns the asymptotic maximum distance in points the thumb can move
    /// past a track boundary during rubber banding for a given control size.
    internal static func rubberBandLimit(for controlSize: ControlSize) -> CGFloat {
        switch controlSize {
        case .mini: return 4.0
        case .small: return 5.0
        case .regular: return 6.0
        case .large: return 8.0
        case .extraLarge: return 10.0
        @unknown default: return 6.0
        }
    }

    /// The default resistance coefficient controlling how quickly the thumb
    /// slows down past a track boundary during rubber banding.
    internal static let rubberBandResistance: CGFloat = 0.3
    /// The asymptotic maximum fraction of the thumb's main-axis length that
    /// compresses against the track boundary.
    internal static let maxSquashFraction: CGFloat = 0.16
    /// The minimum main-axis movement in points required before a track press
    /// transitions from tap-to-seek into 1:1 finger scrubbing.
    internal static let trackDragSlop: CGFloat = 4.0
    /// The minimum interactive touch target size in points.
    public static let minimumTouchTarget: CGFloat = 44.0
}
