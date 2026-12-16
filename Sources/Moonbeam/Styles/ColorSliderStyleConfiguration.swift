import SwiftUI

/// The properties of a styled color slider instance.
public struct ColorSliderStyleConfiguration {

    /// The current progress value of the color slider, normalized between
    /// `0.0` and `1.0`.
    public let value: Double

    /// The resolved color at the slider's current position.
    public let color: Color

    /// A boolean value indicating whether the user is currently dragging the
    /// slider thumb.
    public let isDragging: Bool

    /// The layout orientation of the slider (`.horizontal` or `.vertical`).
    public let axis: Axis

    /// The layout direction of the view.
    public let layoutDirection: LayoutDirection

    /// The rendering style of the draggable thumb.
    public let thumbStyle: ColorSliderThumbStyle

    /// The size of the slider track.
    public let trackSize: CGSize

    /// The calculated spatial offset for the leading edge of the draggable
    /// thumb.
    public let thumbOffset: CGSize

    /// The scalar main-axis offset of the draggable thumb's leading edge.
    public let thumbMainAxisOffset: CGFloat

    /// The resting main-axis bounds of the draggable thumb's leading edge.
    public let thumbMainAxisBounds: ClosedRange<CGFloat>?

    /// The resting size of the draggable thumb.
    public let thumbSize: CGSize

    /// Whether boundary rubber banding is enabled for the slider.
    public let allowsRubberBanding: Bool

    /// The calculated spatial offset for the floating color preview.
    public let previewOffset: CGSize

    /// The anchor point for animating the floating color preview out of the thumb.
    public let previewScaleAnchor: UnitPoint

    /// The number of discrete colors in the data source, or `0` for continuous
    /// sliders.
    public let discreteColorCount: Int

    /// The main-axis length of a single discrete color block, or `0` for
    /// continuous sliders.
    public let discreteBlockLength: CGFloat

    /// The clamped spacing between adjacent discrete color blocks, or `0` for
    /// continuous sliders.
    public let segmentSpacing: CGFloat

    /// The slider track.
    public let track: Track

    /// The draggable thumb.
    public let thumb: Thumb

    /// The floating color preview, otherwise `nil`.
    public let preview: Preview?

    /// A view representing the color slider track.
    public struct Track: View {
        private let content: AnyView
        public var body: some View { content }
        internal init<V: View>(_ content: V) { self.content = AnyView(content) }
    }

    /// A view representing the draggable thumb.
    public struct Thumb: View {
        private let content: AnyView
        public var body: some View { content }
        internal init<V: View>(_ content: V) { self.content = AnyView(content) }
    }

    /// A view representing the floating color preview for the color slider.
    public struct Preview: View {
        private let content: AnyView
        public var body: some View { content }
        internal init<V: View>(_ content: V) { self.content = AnyView(content) }
    }

    /// The clamped main-axis offset, volume-conserving squashed size and
    /// outer boundary alignment for a draggable thumb.
    public struct ThumbBoundaryState: Equatable, Sendable {
        /// The thumb's main-axis offset clamped within its resting bounds.
        public let clampedOffset: CGFloat
        /// The thumb's volume-conserving size when compressed against an outer
        /// boundary, or its resting size when within bounds.
        public let squashedSize: CGSize
        /// The overlay alignment anchoring the thumb to the contacted outer
        /// boundary while the opposite edge compresses inward, or `.center`
        /// when within bounds.
        public let alignment: Alignment

        /// Creates a thumb outer boundary state.
        public init(
            clampedOffset: CGFloat,
            squashedSize: CGSize,
            alignment: Alignment
        ) {
            self.clampedOffset = clampedOffset
            self.squashedSize = squashedSize
            self.alignment = alignment
        }
    }

    /// Computes outer boundary clamping, edge alignment and volume-conserving
    /// squash geometry for a main-axis thumb offset.
    ///
    /// - Parameters:
    ///   - mainAxisOffset: The main-axis offset to evaluate. Defaults to
    ///     `thumbMainAxisOffset`.
    ///   - maximumSquash: The asymptotic maximum squash fraction. Defaults to
    ///     the slider's built-in squash fraction when `allowsRubberBanding` is
    ///     enabled, otherwise `0`.
    /// - Returns: The resolved outer boundary clamping and squash geometry.
    public func thumbBoundaryState(
        for mainAxisOffset: CGFloat? = nil,
        maximumSquash: CGFloat? = nil
    ) -> ThumbBoundaryState {
        let resolvedMaximumSquash = maximumSquash ?? (allowsRubberBanding ? ColorSliderDefaults.maximumSquashFraction : 0)
        return ColorSliderLayout.thumbOuterBoundaryState(
            mainAxisOffset: mainAxisOffset ?? thumbMainAxisOffset,
            bounds: thumbMainAxisBounds,
            thumbSize: thumbSize,
            axis: axis,
            maximumSquash: resolvedMaximumSquash
        )
    }
}
