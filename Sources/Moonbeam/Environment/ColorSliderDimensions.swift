import SwiftUI

/// Encapsulates various layout dimensions for the color slider and its
/// components.
public struct ColorSliderDimensions: Sendable, Hashable {
    /// The length of the slider track along the main axis. If `nil`, the slider
    /// takes up the available space.
    public var length: CGFloat? = nil

    /// The thickness of the slider track along the cross axis. If `nil`, the
    /// track falls back to the native control size.
    public var thickness: CGFloat? = nil

    /// The corner radius of the slider track. If `nil`, the track resolves to
    /// a `Capsule` shape.
    public var cornerRadius: CGFloat? = nil

    /// The thickness of the slider thumb along the main axis. If `nil`, falls
    /// back to the track's `thickness`.
    public var thumbThickness: CGFloat? = nil

    /// The length of the slider thumb along the cross axis. If `nil`, defaults
    /// to twice the track's `thickness`.
    public var thumbLength: CGFloat? = nil

    /// The width and height of the floating color preview. If `nil`, falls back
    /// to the native control size.
    public var previewSize: CGFloat? = nil

    /// The spacing between adjacent color blocks on hard-edge sliders.
    ///
    /// Subtracted from color block lengths so the total track `length` stays
    /// fixed.
    public var colorBlockSpacing: CGFloat? = nil

    /// The corner radius applied to each individual color block on hard-edge
    /// sliders.
    public var colorBlockCornerRadius: CGFloat? = nil

    /// Initializes layout dimensions for a color slider.
    public init(
        length: CGFloat? = nil,
        thickness: CGFloat? = nil,
        cornerRadius: CGFloat? = nil,
        thumbThickness: CGFloat? = nil,
        thumbLength: CGFloat? = nil,
        previewSize: CGFloat? = nil,
        colorBlockSpacing: CGFloat? = nil,
        colorBlockCornerRadius: CGFloat? = nil
    ) {
        self.length = length
        self.thickness = thickness
        self.cornerRadius = cornerRadius
        self.thumbThickness = thumbThickness
        self.thumbLength = thumbLength
        self.previewSize = previewSize
        self.colorBlockSpacing = colorBlockSpacing
        self.colorBlockCornerRadius = colorBlockCornerRadius
    }

    /// Clamps a dimension to a finite, non-negative value, mapping negative or
    /// non-finite inputs to `0`.
    internal static func sanitized(_ value: CGFloat) -> CGFloat {
        guard value.isFinite else { return 0 }
        return max(value, 0)
    }

    internal var sanitizedLength: CGFloat? {
        length.map(Self.sanitized)
    }

    internal var sanitizedCornerRadius: CGFloat? {
        cornerRadius.map(Self.sanitized)
    }

    internal var sanitizedThumbThickness: CGFloat? {
        thumbThickness.map(Self.sanitized)
    }

    internal var sanitizedColorBlockSpacing: CGFloat {
        colorBlockSpacing.map(Self.sanitized) ?? 0
    }

    internal var sanitizedColorBlockCornerRadius: CGFloat? {
        colorBlockCornerRadius.map(Self.sanitized)
    }

    internal func resolvedPreviewSize(for controlSize: ControlSize) -> CGFloat {
        if let previewSize {
            return Self.sanitized(previewSize)
        }
        return ColorSliderDefaults.previewSize(for: controlSize)
    }

    /// Calculates the resolved track thickness, falling back to the control
    /// size default if there is no provided thickness.
    ///
    /// - Parameter controlSize: The active control size from the environment.
    /// - Returns: The resolved track thickness in points.
    public func resolvedTrackThickness(for controlSize: ControlSize) -> CGFloat {
        if let thickness {
            return Self.sanitized(thickness)
        }
        return ColorSliderDefaults.trackThickness(for: controlSize)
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
            let safeLineWidth = Self.sanitized(lineWidth)
            let safePadding = Self.sanitized(padding)
            return resolvedTrackThickness(for: controlSize) + (safePadding * 2) + safeLineWidth
        case .standard:
            if let thumbLength {
                return Self.sanitized(thumbLength)
            }
            return resolvedTrackThickness(for: controlSize) * 2
        }
    }

    /// Calculates the outer cross-axis extent of the slider, including outline
    /// stroke overhang, clamped to at least the track thickness.
    ///
    /// When `thumbVisibility` is `.hidden`, collapses to the resolved track
    /// thickness.
    public func resolvedCrossAxisLength(
        for controlSize: ControlSize,
        thumbStyle: ColorSliderThumbStyle = .standard,
        thumbVisibility: Visibility = .automatic
    ) -> CGFloat {
        let trackThickness = resolvedTrackThickness(for: controlSize)
        guard thumbVisibility != .hidden else { return trackThickness }

        let thumbOuterLength: CGFloat
        switch thumbStyle {
        case .colorOutline(let lineWidth, _):
            thumbOuterLength = resolvedThumbLength(for: controlSize, thumbStyle: thumbStyle)
                + Self.sanitized(lineWidth)
        case .standard:
            thumbOuterLength = resolvedThumbLength(for: controlSize, thumbStyle: thumbStyle)
        }
        return max(trackThickness, thumbOuterLength)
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
        colorBlockSpacing: CGFloat? = nil,
        colorBlockCornerRadius: CGFloat? = nil
    ) {
        if let length { self.length = length }
        if let thickness { self.thickness = thickness }
        if let cornerRadius { self.cornerRadius = cornerRadius }
        if let thumbThickness { self.thumbThickness = thumbThickness }
        if let thumbLength { self.thumbLength = thumbLength }
        if let previewSize { self.previewSize = previewSize }
        if let colorBlockSpacing { self.colorBlockSpacing = colorBlockSpacing }
        if let colorBlockCornerRadius { self.colorBlockCornerRadius = colorBlockCornerRadius }
    }
}
