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
    func colorSliderTrack(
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

    /// Customizes the visibility, style, dimensions and drag scale of the
    /// draggable slider thumb.
    ///
    /// Only non-`nil` parameters override values inherited from ancestor views.
    ///
    /// - Parameters:
    ///   - visibility: The visibility of the draggable thumb. Passing `.hidden`
    ///     omits the thumb and enables track scrubbing by default.
    ///   - style: The visual style of the draggable thumb. Defaults to
    ///     `.colorOutline()` for hard-edge sliders and `.standard` for
    ///     continuous sliders.
    ///   - thickness: The thickness of the thumb along the main axis.
    ///   - length: The length of the thumb along the cross axis.
    ///   - dragScale: The scale applied to the thumb during an active drag.
    func colorSliderThumb(
        _ visibility: Visibility? = nil,
        style: ColorSliderThumbStyle? = nil,
        thickness: CGFloat? = nil,
        length: CGFloat? = nil,
        dragScale: CGFloat? = nil
    ) -> some View {
        self
            .transformEnvironment(\.colorSliderThumbVisibility) {
                if let visibility { $0 = visibility }
            }
            .transformEnvironment(\.colorSliderThumbStyle) {
                if let style { $0 = style }
            }
            .transformEnvironment(\.colorSliderDimensions) { dimensions in
                dimensions.merge(
                    thumbThickness: thickness,
                    thumbLength: length
                )
            }
            .transformEnvironment(\.colorSliderThumbDragScale) {
                if let dragScale { $0 = dragScale }
            }
    }

    /// Customizes the spacing and corner radius of individual segments on
    /// hard-edge sliders.
    ///
    /// Spacing is subtracted from the discrete color blocks so the slider's
    /// total track length remains unchanged. Only non-`nil` parameters override
    /// values inherited from ancestor views.
    ///
    /// - Parameters:
    ///   - spacing: The gap between adjacent discrete color segments.
    ///   - cornerRadius: The continuous corner radius of each discrete segment.
    func colorSliderSegments(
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

    /// Customizes the visibility, placement, spacing, size and hidden scale of
    /// the floating color preview.
    ///
    /// Only non-`nil` parameters override values inherited from ancestor views.
    ///
    /// - Parameters:
    ///   - visibility: The visibility of the floating color preview.
    ///   - position: The placement of the floating color preview relative to
    ///     the slider.
    ///   - spacing: The gap between the slider's outer edge and the preview.
    ///   - size: The width and height of the floating color preview.
    ///   - hiddenScale: The scale of the floating color preview when hidden.
    func colorSliderPreview(
        _ visibility: Visibility? = nil,
        at position: ColorSliderPreviewPosition? = nil,
        spacing: CGFloat? = nil,
        size: CGFloat? = nil,
        hiddenScale: CGFloat? = nil
    ) -> some View {
        self
            .transformEnvironment(\.colorSliderPreviewVisibility) {
                if let visibility { $0 = visibility }
            }
            .transformEnvironment(\.colorSliderPreviewPosition) {
                if let position { $0 = position }
            }
            .transformEnvironment(\.colorSliderPreviewSpacing) {
                if let spacing { $0 = spacing }
            }
            .transformEnvironment(\.colorSliderDimensions) { dimensions in
                dimensions.merge(previewSize: size)
            }
            .transformEnvironment(\.colorSliderPreviewHiddenScale) {
                if let hiddenScale { $0 = hiddenScale }
            }
    }

    /// Customizes gesture and snapping behavior for the color slider.
    ///
    /// Only non-`nil` parameters override values inherited from ancestor views.
    ///
    /// - Parameters:
    ///   - snapsToColor: Whether discrete sliders snap to the center of the
    ///     nearest color block when a drag or tap ends. Defaults to `true` for
    ///     `.colorOutline` hard-edge sliders and `false` otherwise.
    ///   - allowsRubberBanding: Whether dragging past the track bounds applies
    ///     asymptotic rubber banding. Defaults to `true` for visible
    ///     `.colorOutline` hard-edge sliders and `false` otherwise.
    ///   - allowsTapToSeek: Whether tapping directly on the track jumps to that
    ///     position. Defaults to `true` for hard-edge sliders and `false`
    ///     otherwise.
    ///   - allowsTrackScrubbing: Whether touching down and dragging anywhere on
    ///     the track scrubs continuously. Defaults to `true` when
    ///     `.colorSliderThumb(.hidden)` is applied and `false` otherwise.
    ///   - minimumDragDistance: The minimum distance to drag before the slider
    ///     recognizes the gesture. Defaults to `0`.
    func colorSliderInteraction(
        snapsToColor: Bool? = nil,
        allowsRubberBanding: Bool? = nil,
        allowsTapToSeek: Bool? = nil,
        allowsTrackScrubbing: Bool? = nil,
        minimumDragDistance: CGFloat? = nil
    ) -> some View {
        self
            .transformEnvironment(\.colorSliderSnapsToColor) {
                if let snapsToColor { $0 = snapsToColor }
            }
            .transformEnvironment(\.colorSliderAllowsRubberBanding) {
                if let allowsRubberBanding { $0 = allowsRubberBanding }
            }
            .transformEnvironment(\.colorSliderAllowsTapToSeek) {
                if let allowsTapToSeek { $0 = allowsTapToSeek }
            }
            .transformEnvironment(\.colorSliderAllowsTrackScrubbing) {
                if let allowsTrackScrubbing { $0 = allowsTrackScrubbing }
            }
            .transformEnvironment(\.colorSliderDragMinimumDistance) {
                if let minimumDragDistance { $0 = minimumDragDistance }
            }
    }

    /// Customizes VoiceOver and keyboard accessibility behavior for the color
    /// slider.
    ///
    /// Only non-`nil` parameters override values inherited from ancestor views.
    ///
    /// - Parameters:
    ///   - step: The normalized step used for VoiceOver and keyboard arrow key
    ///     adjustments.
    ///   - positionVisibility: Whether VoiceOver announces the slider's
    ///     percentage or discrete position.
    ///   - valueFormatter: A custom VoiceOver formatter overriding default
    ///     value descriptions.
    func colorSliderAccessibility(
        step: Double? = nil,
        positionVisibility: Visibility? = nil,
        valueFormatter: (@Sendable (Double, String?) -> String)? = nil
    ) -> some View {
        self
            .transformEnvironment(\.colorSliderAccessibilityStep) {
                if let step { $0 = step }
            }
            .transformEnvironment(\.colorSliderAccessibilityPositionVisibility) {
                if let positionVisibility { $0 = positionVisibility }
            }
            .transformEnvironment(\.colorSliderAccessibilityValueFormatter) {
                if let valueFormatter { $0 = valueFormatter }
            }
    }
}
