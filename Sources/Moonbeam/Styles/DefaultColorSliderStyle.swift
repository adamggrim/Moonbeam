import SwiftUI

/// The default style applied to a color slider.
///
/// This style includes a glass slider thumb (on supported platforms), rounded
/// geometry and a floating color preview.
public struct DefaultColorSliderStyle: ColorSliderStyle {
    /// Determines when the glass effect is applied to the slider thumb.
    public enum GlassThumb: Sendable, Hashable {
        /// Always renders the draggable thumb with a glass effect.
        case always
        /// Only renders the glass effect during an active drag.
        case whileDragging
        /// Never renders the draggable thumb with a glass effect.
        case never
    }

    /// The shape of the slider track.
    public var trackShape: AnyShape?
    /// The stroke applied to the slider track.
    public var trackStroke: Stroke?
    /// The shadow applied to the slider track.
    public var trackShadow: Shadow?
    /// The shape of the draggable thumb.
    public var thumbShape: AnyShape?
    /// The fill style of the draggable thumb.
    public var thumbFill: AnyShapeStyle
    /// The stroke styling applied to the draggable thumb.
    public var thumbStroke: Stroke?
    /// The shadow applied to the draggable thumb.
    public var thumbShadow: Shadow?
    /// Determines when to render the draggable thumb with a glass effect.
    public var glassThumb: GlassThumb
    /// The shape applied to the floating color preview.
    public var previewShape: AnyShape?
    /// The stroke styling applied to the floating color preview.
    public var previewStroke: Stroke?
    /// The shadow applied to the floating color preview.
    public var previewShadow: Shadow?

    /// Initializes a default color slider style.
    ///
    /// Customize individual components by chaining fluent modifiers such as
    /// `.thumbShape(_:)`, `.thumbFill(_:)` or `.previewShadow(_:)`.
    nonisolated public init() {
        self.trackShape = nil
        self.trackStroke = nil
        self.trackShadow = nil
        self.thumbShape = nil
        self.thumbFill = AnyShapeStyle(.white)
        self.thumbStroke = nil
        self.thumbShadow = Shadow()
        self.glassThumb = .whileDragging
        self.previewShape = nil
        self.previewStroke = nil
        self.previewShadow = Shadow()
    }

    public func makeBody(configuration: Configuration) -> some View {
        DefaultColorSliderStyleView(style: self, configuration: configuration)
    }
}

public extension DefaultColorSliderStyle {
    /// Sets a custom shape for the slider track.
    func trackShape(_ shape: some Shape) -> Self {
        var copy = self
        copy.trackShape = AnyShape(shape)
        return copy
    }

    /// Sets the stroke applied to the slider track.
    func trackStroke(
        _ style: some ShapeStyle,
        lineWidth: CGFloat = ColorSliderDefaults.strokeLineWidth
    ) -> Self {
        var copy = self
        copy.trackStroke = Stroke(style, lineWidth: lineWidth)
        return copy
    }

    /// Sets or removes the stroke applied to the slider track.
    func trackStroke(_ stroke: Stroke?) -> Self {
        var copy = self
        copy.trackStroke = stroke
        return copy
    }

    /// Sets the shadow applied to the slider track.
    func trackShadow(
        color: Color = .black.opacity(0.33),
        radius: CGFloat = 5.0,
        x: CGFloat = 0.0,
        y: CGFloat = 0.0
    ) -> Self {
        var copy = self
        copy.trackShadow = Shadow(color: color, radius: radius, x: x, y: y)
        return copy
    }

    /// Sets or removes the shadow applied to the slider track.
    func trackShadow(_ shadow: Shadow?) -> Self {
        var copy = self
        copy.trackShadow = shadow
        return copy
    }

    /// Sets a custom shape for the draggable thumb.
    func thumbShape(_ shape: some Shape) -> Self {
        var copy = self
        copy.thumbShape = AnyShape(shape)
        return copy
    }

    /// Sets the fill style of the draggable thumb.
    func thumbFill(_ style: some ShapeStyle) -> Self {
        var copy = self
        copy.thumbFill = AnyShapeStyle(style)
        return copy
    }

    /// Sets the stroke applied to the draggable thumb.
    func thumbStroke(
        _ style: some ShapeStyle,
        lineWidth: CGFloat = ColorSliderDefaults.strokeLineWidth
    ) -> Self {
        var copy = self
        copy.thumbStroke = Stroke(style, lineWidth: lineWidth)
        return copy
    }

    /// Sets or removes the stroke applied to the draggable thumb.
    func thumbStroke(_ stroke: Stroke?) -> Self {
        var copy = self
        copy.thumbStroke = stroke
        return copy
    }

    /// Sets the shadow applied to the draggable thumb.
    func thumbShadow(
        color: Color = .black.opacity(0.33),
        radius: CGFloat = 5.0,
        x: CGFloat = 0.0,
        y: CGFloat = 0.0
    ) -> Self {
        var copy = self
        copy.thumbShadow = Shadow(color: color, radius: radius, x: x, y: y)
        return copy
    }

    /// Sets or removes the shadow applied to the draggable thumb.
    func thumbShadow(_ shadow: Shadow?) -> Self {
        var copy = self
        copy.thumbShadow = shadow
        return copy
    }

    /// Sets when the draggable thumb renders with a glass effect.
    func glassThumb(_ behavior: GlassThumb) -> Self {
        var copy = self
        copy.glassThumb = behavior
        return copy
    }

    /// Sets a custom shape for the floating color preview.
    func previewShape(_ shape: some Shape) -> Self {
        var copy = self
        copy.previewShape = AnyShape(shape)
        return copy
    }

    /// Sets the stroke applied to the floating color preview.
    func previewStroke(
        _ style: some ShapeStyle,
        lineWidth: CGFloat = ColorSliderDefaults.strokeLineWidth
    ) -> Self {
        var copy = self
        copy.previewStroke = Stroke(style, lineWidth: lineWidth)
        return copy
    }

    /// Sets or removes the stroke applied to the floating color preview.
    func previewStroke(_ stroke: Stroke?) -> Self {
        var copy = self
        copy.previewStroke = stroke
        return copy
    }

    /// Sets the shadow applied to the floating color preview.
    func previewShadow(
        color: Color = .black.opacity(0.33),
        radius: CGFloat = 5.0,
        x: CGFloat = 0.0,
        y: CGFloat = 0.0
    ) -> Self {
        var copy = self
        copy.previewShadow = Shadow(color: color, radius: radius, x: x, y: y)
        return copy
    }

    /// Sets or removes the shadow applied to the floating color preview.
    func previewShadow(_ shadow: Shadow?) -> Self {
        var copy = self
        copy.previewShadow = shadow
        return copy
    }
}

private struct DefaultColorSliderStyleView: View {
    let style: DefaultColorSliderStyle
    let configuration: ColorSliderStyleConfiguration

    @Environment(\.colorSliderDimensions) private var dimensions
    @Environment(\.colorSliderThumbVisibility) private var thumbVisibility
    @Environment(\.colorSliderThumbDragScale) private var thumbDragScale
    @Environment(\.colorSliderPreviewHiddenScale) private var previewHiddenScale
    @Environment(\.colorSliderPreviewVisibility) private var previewVisibility
    @Environment(\.controlSize) private var controlSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var resolvedAnimation: Animation? {
        reduceMotion ? nil : ColorSliderDefaults.animation
    }

    var body: some View {
        ZStack(alignment: configuration.axis == .horizontal ? .leading : .bottom) {

            configuration.track
                .clipShape(resolvedTrackShape)
                .overlay {
                    if let stroke = style.trackStroke {
                        resolvedTrackShape.stroke(stroke.style, lineWidth: stroke.lineWidth)
                    }
                }
                .shadow(
                    color: style.trackShadow?.color ?? .clear,
                    radius: style.trackShadow?.radius ?? 0,
                    x: style.trackShadow?.x ?? 0,
                    y: style.trackShadow?.y ?? 0
                )

            if thumbVisibility != .hidden {
                configuration.thumb
                    .modifier(
                        SquashThumbModifier(
                            mainAxisOffset: configuration.thumbMainAxisOffset,
                            configuration: configuration,
                            hoverShape: resolvedThumbShape
                        ) { squashedSize, clampedOffset in
                            let dynamicScale: CGFloat = configuration.isDragging ? thumbDragScale : 1.0

                            Group {
                                switch configuration.thumbStyle {
                                case .colorOutline(let lineWidth, let padding):
                                    let strokeStyle = style.thumbStroke?.style ?? style.thumbFill
                                    let strokeWidth = style.thumbStroke?.lineWidth ?? lineWidth
                                    if let customShape = style.thumbShape {
                                        customShape.stroke(strokeStyle, lineWidth: strokeWidth)
                                    } else {
                                        resolvedColorOutlineShape(
                                            lineWidth: lineWidth,
                                            padding: padding,
                                            normalizedValue: effectiveNormalizedValue(for: clampedOffset)
                                        )
                                        .stroke(strokeStyle, lineWidth: strokeWidth)
                                    }

                                case .standard:
                                    let shape = resolvedThumbShape
                                    let isGlassActive: Bool = {
                                        if #available(iOS 26.0, macOS 26.0, *) {
                                            return style.glassThumb == .always
                                                || (style.glassThumb == .whileDragging && configuration.isDragging)
                                        }
                                        return false
                                    }()

                                    Group {
#if compiler(>=6.2)
                                        if #available(iOS 26.0, macOS 26.0, *), style.glassThumb != .never {
                                            Color.clear
                                                .glassEffect(
                                                    isGlassActive ? .regular.interactive(true) : .identity,
                                                    in: shape
                                                )
                                                .overlay(
                                                    shape.fill(style.thumbFill).opacity(isGlassActive ? 0.0 : 1.0)
                                                )
                                                .transaction(value: isGlassActive) { transaction in
                                                    transaction.animation = resolvedAnimation
                                                }
                                        } else {
                                            shape.fill(style.thumbFill)
                                        }
#else
                                        shape.fill(style.thumbFill)
#endif
                                    }
                                    .overlay {
                                        if let stroke = style.thumbStroke {
                                            shape.stroke(stroke.style, lineWidth: stroke.lineWidth)
                                        }
                                    }
                                }
                            }
                            .frame(width: squashedSize.width, height: squashedSize.height)
                            .animation(resolvedAnimation) { content in
                                content.scaleEffect(dynamicScale)
                            }
                            .shadow(
                                color: style.thumbShadow?.color ?? .clear,
                                radius: style.thumbShadow?.radius ?? 0,
                                x: style.thumbShadow?.x ?? 0,
                                y: style.thumbShadow?.y ?? 0
                            )
                            .allowsHitTesting(false)
                        }
                    )
            }

            if let preview = configuration.preview {
                let isPreviewVisible = previewVisibility == .visible || configuration.isDragging

                Group(subviews: preview) { subviews in
                    if !subviews.isEmpty {
                        ZStack {
                            subviews
                        }
                        .frame(width: resolvedPreviewSize, height: resolvedPreviewSize)
                        .clipShape(resolvedPreviewShape)
                        .overlay {
                            if let stroke = style.previewStroke {
                                resolvedPreviewShape.stroke(stroke.style, lineWidth: stroke.lineWidth)
                            }
                        }
                        .shadow(
                            color: style.previewShadow?.color ?? .clear,
                            radius: style.previewShadow?.radius ?? 0,
                            x: style.previewShadow?.x ?? 0,
                            y: style.previewShadow?.y ?? 0
                        )
                        .animation(resolvedAnimation) { content in
                            content
                                .scaleEffect(
                                    isPreviewVisible ? 1.0 : previewHiddenScale,
                                    anchor: configuration.previewScaleAnchor
                                )
                                .opacity(isPreviewVisible ? 1.0 : 0.0)
                        }
                        .allowsHitTesting(false)
                        .offset(configuration.previewOffset)
                    }
                }
            }
        }
    }

    private var resolvedTrackShape: AnyShape {
        if let shape = style.trackShape { return shape }
        if let radius = dimensions.sanitizedCornerRadius {
            return AnyShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        } else {
            return AnyShape(Capsule(style: .continuous))
        }
    }

    /// Maps the live main-axis thumb offset back to a normalized slider value
    /// so outline corner radii morph in lockstep with thumb motion.
    private func effectiveNormalizedValue(for offset: CGFloat) -> Double {
        guard configuration.discreteColorCount > 1,
              let bounds = configuration.thumbMainAxisBounds,
              bounds.upperBound > bounds.lowerBound
        else {
            return configuration.value
        }

        let progress = Double((offset - bounds.lowerBound) / (bounds.upperBound - bounds.lowerBound))
        let clampedProgress = min(max(progress, 0.0), 1.0)
        let blockIndex = clampedProgress * Double(configuration.discreteColorCount - 1)
        return (blockIndex + 0.5) / Double(configuration.discreteColorCount)
    }

    /// Resolves the rounded-rectangle geometry for a `.colorOutline` thumb so
    /// corner radius transitions remain animatable and concentric with either
    /// flush tracks or rounded discrete segments.
    private func resolvedColorOutlineShape(
        lineWidth: CGFloat,
        padding: CGFloat,
        normalizedValue: Double? = nil
    ) -> UnevenRoundedRectangle {
        let discreteColorCount = configuration.discreteColorCount
        let value = normalizedValue ?? configuration.value
        let trackThickness = dimensions.resolvedTrackThickness(for: controlSize)
        let strokeWidth = ColorSliderDimensions.sanitized(style.thumbStroke?.lineWidth ?? lineWidth)
        let safePadding = ColorSliderDimensions.sanitized(padding)
        let outlineGrowth = safePadding + (strokeWidth / 2)

        let trackLength = configuration.axis == .horizontal
            ? configuration.trackSize.width
            : configuration.trackSize.height
        let maxSpacing = (discreteColorCount > 1 && trackLength > 0)
            ? (trackLength / CGFloat(discreteColorCount - 1))
            : 0
        let effectiveSpacing = min(dimensions.sanitizedSegmentSpacing, maxSpacing)
        let blockLength: CGFloat = discreteColorCount > 0
            ? max(
                0,
                (trackLength - effectiveSpacing * CGFloat(discreteColorCount - 1))
                    / CGFloat(discreteColorCount)
            )
            : trackThickness

        let innerRadius: CGFloat
        if let rawSegmentRadius = dimensions.sanitizedSegmentCornerRadius {
            let maxSegmentRadius = blockLength > 0
                ? (min(blockLength, trackThickness) / 2)
                : (trackThickness / 2)
            let clampedSegmentRadius = min(rawSegmentRadius, max(0, maxSegmentRadius))
            innerRadius = clampedSegmentRadius > 0 ? (clampedSegmentRadius + outlineGrowth) : 0
        } else {
            innerRadius = 0
        }

        let baseRadius = dimensions.sanitizedCornerRadius ?? (trackThickness / 2)
        let outerRadius = max(innerRadius, baseRadius > 0 ? (baseRadius + outlineGrowth) : 0)

        if discreteColorCount <= 1 {
            return UnevenRoundedRectangle(
                topLeadingRadius: outerRadius,
                bottomLeadingRadius: outerRadius,
                bottomTrailingRadius: outerRadius,
                topTrailingRadius: outerRadius,
                style: .continuous
            )
        }

        // Morph the outer corners from the outer track radius to the interior segment radius.
        let firstBlockMultiplier = max(0.0, min(1.0, 2.0 * (1.0 - (value * Double(discreteColorCount)))))
        let lastBlockMultiplier = max(
            0.0, min(1.0, 2.0 * ((value * Double(discreteColorCount)) - Double(discreteColorCount - 1)))
        )

        let firstRadius = innerRadius + (outerRadius - innerRadius) * firstBlockMultiplier
        let lastRadius = innerRadius + (outerRadius - innerRadius) * lastBlockMultiplier

        if configuration.axis == .horizontal {
            return UnevenRoundedRectangle(
                topLeadingRadius: firstRadius,
                bottomLeadingRadius: firstRadius,
                bottomTrailingRadius: lastRadius,
                topTrailingRadius: lastRadius,
                style: .continuous
            )
        } else {
            return UnevenRoundedRectangle(
                topLeadingRadius: lastRadius,
                bottomLeadingRadius: firstRadius,
                bottomTrailingRadius: firstRadius,
                topTrailingRadius: lastRadius,
                style: .continuous
            )
        }
    }

    private var resolvedThumbShape: AnyShape {
        if let shape = style.thumbShape { return shape }
        switch configuration.thumbStyle {
        case .colorOutline(let lineWidth, let padding):
            return AnyShape(resolvedColorOutlineShape(lineWidth: lineWidth, padding: padding))
        case .standard:
            return AnyShape(Capsule(style: .continuous))
        }
    }

    private var resolvedPreviewSize: CGFloat {
        dimensions.resolvedPreviewSize(for: controlSize)
    }

    private var resolvedPreviewShape: AnyShape {
        if let shape = style.previewShape { return shape }
        return AnyShape(
            RoundedRectangle(
                cornerRadius: resolvedPreviewSize * ColorSliderDefaults.previewCornerRadiusMultiplier,
                style: .continuous
            )
        )
    }
}

private struct SquashThumbModifier<Visual: View>: ViewModifier, Animatable {
    var mainAxisOffset: CGFloat
    let configuration: ColorSliderStyleConfiguration
    let hoverShape: AnyShape
    @ViewBuilder let visual: @MainActor (CGSize, CGFloat) -> Visual

    nonisolated var animatableData: CGFloat {
        get { mainAxisOffset }
        set { mainAxisOffset = newValue }
    }

    func body(content: Content) -> some View {
        let state = configuration.thumbBoundaryState(for: mainAxisOffset)
        let isRTL = configuration.layoutDirection == .rightToLeft
        let xOffset = configuration.axis == .horizontal ? (isRTL ? -state.clampedOffset : state.clampedOffset) : 0
        let yOffset = configuration.axis == .horizontal ? 0 : -state.clampedOffset

        content
            .overlay(alignment: state.alignment) {
                visual(state.squashedSize, state.clampedOffset)
            }
#if !os(macOS)
            .contentShape(.hoverEffect, hoverShape)
            .hoverEffect()
#endif
            .offset(x: xOffset, y: yOffset)
    }
}

public extension ColorSliderStyle where Self == DefaultColorSliderStyle {
    static var automatic: DefaultColorSliderStyle { DefaultColorSliderStyle() }
}
