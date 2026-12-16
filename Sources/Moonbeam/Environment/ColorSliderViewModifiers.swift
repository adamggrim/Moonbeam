import SwiftUI

/// The position of the floating color preview relative to the slider.
public enum ColorSliderPreviewPosition: Sendable, Hashable {
    /// Positions the floating color preview above a horizontal slider, or on
    /// the leading side of a vertical slider.
    case topLeading

    /// Positions the floating color preview below a horizontal slider, or on
    /// the trailing side of a vertical slider.
    case bottomTrailing
}

/// Determines the rendering style of the draggable thumb.
public enum ColorSliderThumbStyle: Sendable, Hashable {
    /// The standard solid draggable thumb shape.
    case standard

    /// An outline wrapping the selected discrete color section of a hard-edge
    /// slider.
    ///
    /// - Parameters:
    ///   - lineWidth: The thickness of the outline stroke.
    ///   - padding: The empty space between the color section and the outline.
    case colorOutline(lineWidth: CGFloat = 2.0, padding: CGFloat = 4.0)

    /// Resolves the effective thumb style, defaulting to `.colorOutline()` for
    /// hard-edge sliders and `.standard` for continuous sliders.
    internal static func resolved(
        _ explicitStyle: ColorSliderThumbStyle?,
        discreteColorCount: Int
    ) -> ColorSliderThumbStyle {
        explicitStyle ?? (discreteColorCount > 0 ? .colorOutline() : .standard)
    }
}

// MARK: - Environment values

private struct AccessibilityFormatterKey: EnvironmentKey {
    static let defaultValue: (@Sendable (Double, String?) -> String)? = nil
}

extension EnvironmentValues {
    @Entry public internal(set) var colorSliderThumbStyle: ColorSliderThumbStyle? = nil
    @Entry public internal(set) var colorSliderThumbVisibility: Visibility = .automatic
    @Entry public internal(set) var colorSliderSnapsToColor: Bool? = nil
    @Entry public internal(set) var colorSliderAllowsRubberBanding: Bool? = nil
    @Entry public internal(set) var colorSliderAllowsTapToSeek: Bool? = nil
    @Entry public internal(set) var colorSliderAllowsTrackScrubbing: Bool? = nil

    public internal(set) var colorSliderAccessibilityValueFormatter: (@Sendable (Double, String?) -> String)? {
        get { self[AccessibilityFormatterKey.self] }
        set { self[AccessibilityFormatterKey.self] = newValue }
    }
    @Entry public internal(set) var colorSliderPreviewPosition: ColorSliderPreviewPosition? = nil
    @Entry public internal(set) var colorSliderPreviewSpacing: CGFloat? = nil
    @Entry public internal(set) var colorSliderPreviewVisibility: Visibility = .automatic
    @Entry public internal(set) var colorSliderPreviewHiddenScale: CGFloat = ColorSliderDefaults.previewHiddenScale
    @Entry public internal(set) var colorSliderThumbDragScale: CGFloat = ColorSliderDefaults.thumbDragScale
    @Entry public internal(set) var colorSliderDimensions: ColorSliderDimensions = ColorSliderDimensions()
    @Entry public internal(set) var colorSliderDragMinimumDistance: CGFloat = 0
    @Entry public internal(set) var colorSliderAccessibilityStep: Double = ColorSliderDefaults.accessibilityStep
    @Entry public internal(set) var colorSliderAccessibilityPositionVisibility: Visibility = .automatic
}

// MARK: - View modifiers

public extension View {
    /// Customizes the track geometry of the color slider.
    ///
    /// Only non-`nil` parameters override values inherited from ancestor views.
    ///
    /// - Parameters:
    ///   - length: The length of the slider track along the main axis.
    ///   - thickness: The thickness of the slider track along the cross axis.
    ///   - cornerRadius: The corner radius of the slider track.
    func colorSliderTrackDimensions(
        length: CGFloat? = nil,
        thickness: CGFloat? = nil,
        cornerRadius: CGFloat? = nil
    ) -> some View {
        transformEnvironment(\.colorSliderDimensions) { dimensions in
            dimensions.merge(
                length: length,
                thickness: thickness,
                cornerRadius: cornerRadius
            )
        }
    }

    /// Customizes the dimensions of the draggable slider thumb.
    ///
    /// Only non-`nil` parameters override values inherited from ancestor views.
    ///
    /// - Parameters:
    ///   - thickness: The thickness of the thumb along the main axis.
    ///   - length: The length of the thumb along the cross axis.
    func colorSliderThumbDimensions(
        thickness: CGFloat? = nil,
        length: CGFloat? = nil
    ) -> some View {
        transformEnvironment(\.colorSliderDimensions) { dimensions in
            dimensions.merge(
                thumbThickness: thickness,
                thumbLength: length
            )
        }
    }

    /// Customizes the spacing and corner radius of individual segments on
    /// hard-edge sliders.
    ///
    /// Spacing is subtracted from the discrete color blocks so the slider's
    /// total track length remains unchanged.
    ///
    /// - Parameters:
    ///   - spacing: The gap between adjacent discrete color segments.
    ///   - cornerRadius: The continuous corner radius of each discrete segment.
    func colorSliderSegmentDimensions(
        spacing: CGFloat? = nil,
        cornerRadius: CGFloat? = nil
    ) -> some View {
        transformEnvironment(\.colorSliderDimensions) { dimensions in
            dimensions.merge(
                segmentSpacing: spacing,
                segmentCornerRadius: cornerRadius
            )
        }
    }

    /// Sets the scale applied to the thumb during an active drag interaction.
    func colorSliderThumbDragScale(_ scale: CGFloat) -> some View {
        environment(\.colorSliderThumbDragScale, scale)
    }

    /// Sets the width and height of the floating color preview.
    func colorSliderPreviewSize(_ size: CGFloat) -> some View {
        transformEnvironment(\.colorSliderDimensions) { dimensions in
            dimensions.merge(previewSize: size)
        }
    }

    /// Sets the scale of the floating color preview when it is hidden.
    func colorSliderPreviewHiddenScale(_ scale: CGFloat) -> some View {
        environment(\.colorSliderPreviewHiddenScale, scale)
    }

    /// Customizes the minimum distance to drag the thumb before the slider
    /// recognizes the drag. Defaults to 0.
    func colorSliderDragMinimumDistance(_ distance: CGFloat) -> some View {
        environment(\.colorSliderDragMinimumDistance, distance)
    }

    /// Customizes the step percentage used when adjusting the slider via
    /// VoiceOver or keyboard arrow keys.
    func colorSliderAccessibilityStep(_ step: Double) -> some View {
        environment(\.colorSliderAccessibilityStep, step)
    }

    /// Customizes the position and optional spacing of the floating color
    /// preview.
    ///
    /// When `spacing` is `nil`, preserves any spacing inherited from an
    /// ancestor view.
    func colorSliderPreviewPosition(_ position: ColorSliderPreviewPosition, spacing: CGFloat? = nil) -> some View {
        self
            .environment(\.colorSliderPreviewPosition, position)
            .transformEnvironment(\.colorSliderPreviewSpacing) { currentSpacing in
                if let spacing {
                    currentSpacing = spacing
                }
            }
    }

    /// Sets the visibility of the floating color preview.
    func colorSliderPreviewVisibility(_ visibility: Visibility) -> some View {
        environment(\.colorSliderPreviewVisibility, visibility)
    }

    /// Sets whether the slider announces its percentage or discrete position
    /// in VoiceOver.
    func colorSliderAccessibilityPositionVisibility(_ visibility: Visibility) -> some View {
        environment(\.colorSliderAccessibilityPositionVisibility, visibility)
    }

    /// Sets a custom VoiceOver formatter to override default descriptions.
    func colorSliderAccessibilityValueFormatter(_ formatter: @escaping @Sendable (Double, String?) -> String) -> some View {
        environment(\.colorSliderAccessibilityValueFormatter, formatter)
    }

    /// Sets the visual style of the draggable thumb.
    ///
    /// Defaults to `.colorOutline()` for hard-edge sliders and `.standard` for
    /// continuous sliders. Selecting `.colorOutline` on a hard-edge track
    /// enables discrete color snapping and boundary rubber banding by default.
    func colorSliderThumbStyle(_ style: ColorSliderThumbStyle) -> some View {
        environment(\.colorSliderThumbStyle, style)
    }

    /// Sets the visibility of the draggable thumb.
    ///
    /// Passing `.hidden` omits the thumb and enables track scrubbing by
    /// default.
    func colorSliderThumbVisibility(_ visibility: Visibility) -> some View {
        environment(\.colorSliderThumbVisibility, visibility)
    }

    /// Determines whether the slider automatically snaps to the center of the
    /// nearest discrete color block when a drag or tap ends.
    ///
    /// Applies only to discrete color providers such as `HardEdgeColors`.
    /// Defaults to `true` for `.colorOutline` thumbs and `false` for
    /// `.standard` thumbs.
    func colorSliderSnapsToColor(_ snaps: Bool = true) -> some View {
        environment(\.colorSliderSnapsToColor, snaps)
    }

    /// Determines whether dragging past the start or end of the slider track
    /// applies asymptotic rubber banding.
    ///
    /// Defaults to `true` for `.colorOutline` hard-edge sliders where the thumb
    /// is visible, and `false` otherwise.
    func colorSliderAllowsRubberBanding(_ allowed: Bool = true) -> some View {
        environment(\.colorSliderAllowsRubberBanding, allowed)
    }

    /// Determines whether tapping directly on the slider track jumps to that
    /// position.
    ///
    /// Respects discrete color snapping and animation settings when enabled.
    /// Defaults to `true` for hard-edge sliders and `false` otherwise.
    func colorSliderAllowsTapToSeek(_ allowed: Bool = true) -> some View {
        environment(\.colorSliderAllowsTapToSeek, allowed)
    }

    /// Determines whether touching down and dragging anywhere on the slider
    /// track immediately jumps to that position, opens the floating color
    /// preview and scrubs continuously until release.
    ///
    /// Defaults to `true` when `.colorSliderThumbVisibility(.hidden)` is
    /// applied and `false` otherwise.
    func colorSliderAllowsTrackScrubbing(_ allowed: Bool = true) -> some View {
        environment(\.colorSliderAllowsTrackScrubbing, allowed)
    }
}
