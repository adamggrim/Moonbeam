import SwiftUI

public extension DefaultColorSliderStyle {
    /// Defines the stroke style and width applied to slider components.
    struct Stroke: Sendable {
        /// The styling applied to the stroke.
        ///
        /// Because this property accepts `AnyShapeStyle`, it supports any type that
        /// conforms to `ShapeStyle`, including colors (`Color.red`), gradients
        /// (`LinearGradient`), hierarchical styles (`.secondary`) or background
        /// materials (`.ultraThinMaterial`).
        public var style: AnyShapeStyle

        /// The thickness of the stroke in points.
        public var lineWidth: CGFloat

        /// Creates a stroke with a given style and line width.
        ///
        /// - Parameters:
        ///   - style: The shape style for drawing the stroke.
        ///   - lineWidth: The width of the stroke, in points. Defaults to
        ///     `ColorSliderDefaults.strokeLineWidth`.
        public init<S: ShapeStyle>(
            _ style: S,
            lineWidth: CGFloat = ColorSliderDefaults.strokeLineWidth
        ) {
            self.style = AnyShapeStyle(style)
            self.lineWidth = lineWidth
        }
    }

    /// Defines the shadow applied to slider components.
    struct Shadow: Sendable, Hashable {
        /// The color of the shadow.
        public var color: Color

        /// The blur radius of the shadow.
        public var radius: CGFloat

        /// The horizontal offset of the shadow.
        public var x: CGFloat

        /// The vertical offset of the shadow.
        public var y: CGFloat

        /// Initializes a new shadow.
        ///
        /// - Parameters:
        ///   - color: The color of the shadow. Defaults to a semi-transparent
        ///     black.
        ///   - radius: The blur radius. Defaults to 5.
        ///   - x: The horizontal offset. Defaults to 0.
        ///   - y: The vertical offset. Defaults to 0.
        public init(
            color: Color = .black.opacity(ColorSliderDefaults.shadowOpacity),
            radius: CGFloat = ColorSliderDefaults.shadowRadius,
            x: CGFloat = ColorSliderDefaults.shadowX,
            y: CGFloat = ColorSliderDefaults.shadowY
        ) {
            self.color = color
            self.radius = radius
            self.x = x
            self.y = y
        }
    }
}
