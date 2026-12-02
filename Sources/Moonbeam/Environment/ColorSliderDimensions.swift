import SwiftUI

/// Encapsulates various layout dimensions for the color slider and its
/// components.
public struct ColorSliderDimensions: Sendable, Equatable {
    /// The length of the slider track. If `nil`, the slider takes up the
    /// available space.
    public var length: CGFloat? = nil

    /// The thickness of the slider track. If `nil`, the track falls back to the
    /// native control size.
    public var thickness: CGFloat? = nil

    /// The corner radius of the slider track. If `nil`, the track resolves to
    /// a `Capsule` shape.
    public var cornerRadius: CGFloat? = nil

    /// The thickness of the slider thumb. If `nil`, falls back to the track's
    /// `thickness`.
    public var thumbThickness: CGFloat? = nil

    /// The length of the slider thumb. If `nil`, defaults to twice the track's
    /// `thickness`.
    public var thumbLength: CGFloat? = nil

    /// The width and height of the floating color preview. If `nil`, falls back
    /// to the native control size.
    public var previewSize: CGFloat? = nil

    /// The scale of the floating color preview when it is hidden and not
    /// actively being dragged.
    public var previewHiddenScale: CGFloat = ColorSliderDefaults.previewHiddenScale

    /// The scale applied to the thumb during an active drag interaction.
    public var thumbDragScale: CGFloat = ColorSliderDefaults.thumbDragScale

    /// Initializes layout dimensions for a color slider.
    public init(
        length: CGFloat? = nil,
        thickness: CGFloat? = nil,
        cornerRadius: CGFloat? = nil,
        thumbThickness: CGFloat? = nil,
        thumbLength: CGFloat? = nil,
        previewSize: CGFloat? = nil,
        previewHiddenScale: CGFloat = ColorSliderDefaults.previewHiddenScale,
        thumbDragScale: CGFloat = ColorSliderDefaults.thumbDragScale
    ) {
        self.length = length
        self.thickness = thickness
        self.cornerRadius = cornerRadius
        self.thumbThickness = thumbThickness
        self.thumbLength = thumbLength
        self.previewSize = previewSize
        self.previewHiddenScale = previewHiddenScale
        self.thumbDragScale = thumbDragScale
    }

    /// Calculates the resolved track thickness, falling back to the control
    /// size default if there is no provided thickness.
    ///
    /// - Parameter controlSize: The active control size from the environment.
    /// - Returns: The resolved track thickness in points.
    public func resolvedTrackThickness(for controlSize: ControlSize) -> CGFloat {
        thickness ?? ColorSliderDefaults.trackThickness(for: controlSize)
    }

    /// Calculates the resolved thumb length along the cross axis.
    ///
    /// For `.colorOutline` thumbs, equals the resolved track thickness plus
    /// both sides' outline padding and stroke width. For `.standard` thumbs,
    /// defaults to twice the resolved track thickness.
    ///
    /// - Parameters:
    ///   - controlSize: The active control size from the environment.
    ///   - thumbStyle: The active thumb style from the environment.
    /// - Returns: The resolved thumb length in points.
    public func resolvedThumbLength(
        for controlSize: ControlSize,
        thumbStyle: ColorSliderThumbStyle = .standard
    ) -> CGFloat {
        switch thumbStyle {
        case .colorOutline(let lineWidth, let padding):
            return resolvedTrackThickness(for: controlSize) + (padding * 2) + lineWidth
        case .standard:
            return thumbLength ?? (resolvedTrackThickness(for: controlSize) * 2)
        }
    }

    /// Calculates the outer cross-axis extent of the slider, including outline
    /// stroke overhang, clamped to at least the track thickness.
    public func resolvedCrossAxisLength(
        for controlSize: ControlSize,
        thumbStyle: ColorSliderThumbStyle = .standard
    ) -> CGFloat {
        let thumbOuterLength: CGFloat
        switch thumbStyle {
        case .colorOutline(let lineWidth, _):
            thumbOuterLength = resolvedThumbLength(for: controlSize, thumbStyle: thumbStyle) + lineWidth
        case .standard:
            thumbOuterLength = resolvedThumbLength(for: controlSize, thumbStyle: thumbStyle)
        }
        return max(resolvedTrackThickness(for: controlSize), thumbOuterLength)
    }

    /// Overrides non-`nil` dimension properties while preserving existing
    /// values.
    internal mutating func merge(
        length: CGFloat? = nil,
        thickness: CGFloat? = nil,
        cornerRadius: CGFloat? = nil,
        thumbThickness: CGFloat? = nil,
        thumbLength: CGFloat? = nil,
        previewSize: CGFloat? = nil,
        previewHiddenScale: CGFloat? = nil,
        thumbDragScale: CGFloat? = nil
    ) {
        if let length { self.length = length }
        if let thickness { self.thickness = thickness }
        if let cornerRadius { self.cornerRadius = cornerRadius }
        if let thumbThickness { self.thumbThickness = thumbThickness }
        if let thumbLength { self.thumbLength = thumbLength }
        if let previewSize { self.previewSize = previewSize }
        if let previewHiddenScale { self.previewHiddenScale = previewHiddenScale }
        if let thumbDragScale { self.thumbDragScale = thumbDragScale }
    }
}
