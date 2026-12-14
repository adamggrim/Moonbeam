import SwiftUI

/// An isolated view responsible for rendering the floating color preview.
public struct ColorSliderPreview: View {
    /// The color displayed in the preview.
    public let color: Color
    /// The dimensions for the preview's size and position.
    public let dimensions: ColorSliderDimensions
    @Environment(\.controlSize) private var controlSize

    /// Creates a new floating color preview.
    ///
    /// - Parameters:
    ///   - color: The color displayed in the preview.
    ///   - dimensions: The dimensions for the preview's size and position.
    public init(
        color: Color,
        dimensions: ColorSliderDimensions = ColorSliderDimensions()
    ) {
        self.color = color
        self.dimensions = dimensions
    }

    public var body: some View {
        let size = dimensions.resolvedPreviewSize(for: controlSize)
        Rectangle()
            .fill(color)
            .frame(width: size, height: size)
    }
}
