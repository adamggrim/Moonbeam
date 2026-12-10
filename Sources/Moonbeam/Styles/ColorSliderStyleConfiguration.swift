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

    /// The resolved visual rendering style of the draggable thumb.
    public let thumbStyle: ColorSliderThumbStyle

    /// The calculated spatial offset for the leading edge of the draggable
    /// thumb.
    public let thumbOffset: CGSize

    /// The scalar main-axis offset of the draggable thumb's leading edge.
    internal let thumbMainAxisOffset: CGFloat

    /// The resting main-axis bounds of the draggable thumb's leading edge.
    internal let thumbMainAxisBounds: ClosedRange<CGFloat>?

    /// The resting size of the draggable thumb.
    internal let thumbSize: CGSize

    /// Whether boundary rubber banding is enabled for the slider.
    internal let rubberBanding: Bool

    /// The calculated spatial offset for the floating color preview.
    public let previewOffset: CGSize

    /// The anchor point for animating the floating color preview out of the thumb.
    public let previewScaleAnchor: UnitPoint

    /// The number of discrete colors in the data source.
    ///
    /// Numbered at zero for non-hard edge sliders.
    public let colorCount: Int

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
}
