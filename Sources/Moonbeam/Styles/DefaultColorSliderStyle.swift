import SwiftUI

/// The default style applied to a color slider.
///
/// This style includes a Liquid Glass slider thumb (on supported platforms),
/// rounded geometry and a floating color preview.
public struct DefaultColorSliderStyle: ColorSliderStyle {
    /// Determines when the Liquid Glass effect is applied to the slider thumb.
    public enum LiquidGlassThumb: Sendable, Hashable {
        /// Always renders the draggable thumb with Liquid Glass.
        case always
        /// Only renders Liquid Glass during an active drag.
        case dragging
        /// Never renders the draggable thumb with Liquid Glass.
        case disabled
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
    /// Determines when to render the draggable thumb with Liquid Glass.
    public var liquidGlassThumb: LiquidGlassThumb
    /// The shape applied to the floating color preview.
    public var previewShape: AnyShape?
    /// The stroke styling applied to the floating color preview.
    public var previewStroke: Stroke?
    /// The shadow applied to the floating color preview.
    public var previewShadow: Shadow?

    /// Initializes a default color slider style.
    ///
    /// - Parameters:
    ///   - trackShape: The shape of the slider track.
    ///   - trackStroke: The stroke applied to the slider track.
    ///   - trackShadow: The shadow applied to the slider track.
    ///   - thumbShape: The shape of the draggable thumb.
    ///   - thumbFill: The fill style of the draggable thumb. Defaults to
    ///   `.white`.
    ///   - thumbStroke: The stroke styling applied to the draggable thumb.
    ///   - thumbShadow: The shadow applied to the draggable thumb. Pass `nil`
    ///     for no shadow.
    ///   - liquidGlassThumb: Determines when to render the thumb with Liquid
    ///     Glass. Defaults to `.dragging`.
    ///   - previewShape: The shape applied to the floating color preview.
    ///   - previewStroke: The stroke styling applied to the floating color
    ///     preview.
    ///   - previewShadow: The shadow applied to the floating color preview.
    ///     Pass `nil` for no shadow.
    public init(
        trackShape: AnyShape? = nil,
        trackStroke: Stroke? = nil,
        trackShadow: Shadow? = nil,
        thumbShape: AnyShape? = nil,
        thumbFill: AnyShapeStyle = AnyShapeStyle(.white),
        thumbStroke: Stroke? = nil,
        thumbShadow: Shadow? = Shadow(),
        liquidGlassThumb: LiquidGlassThumb = .dragging,
        previewShape: AnyShape? = nil,
        previewStroke: Stroke? = nil,
        previewShadow: Shadow? = Shadow()
    ) {
        self.trackShape = trackShape
        self.trackStroke = trackStroke
        self.trackShadow = trackShadow
        self.thumbShape = thumbShape
        self.thumbFill = thumbFill
        self.thumbStroke = thumbStroke
        self.thumbShadow = thumbShadow
        self.liquidGlassThumb = liquidGlassThumb
        self.previewShape = previewShape
        self.previewStroke = previewStroke
        self.previewShadow = previewShadow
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
        color: Color = .black.opacity(ColorSliderDefaults.shadowOpacity),
        radius: CGFloat = ColorSliderDefaults.shadowRadius,
        x: CGFloat = ColorSliderDefaults.shadowX,
        y: CGFloat = ColorSliderDefaults.shadowY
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
        color: Color = .black.opacity(ColorSliderDefaults.shadowOpacity),
        radius: CGFloat = ColorSliderDefaults.shadowRadius,
        x: CGFloat = ColorSliderDefaults.shadowX,
        y: CGFloat = ColorSliderDefaults.shadowY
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

    /// Sets when the draggable thumb renders with Liquid Glass.
    func liquidGlassThumb(_ mode: LiquidGlassThumb) -> Self {
        var copy = self
        copy.liquidGlassThumb = mode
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
        color: Color = .black.opacity(ColorSliderDefaults.shadowOpacity),
        radius: CGFloat = ColorSliderDefaults.shadowRadius,
        x: CGFloat = ColorSliderDefaults.shadowX,
        y: CGFloat = ColorSliderDefaults.shadowY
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
                                    let isLiquidGlassActive: Bool = {
                                        if #available(iOS 26.0, macOS 26.0, *) {
                                            return style.liquidGlassThumb == .always
                                                || (style.liquidGlassThumb == .dragging && configuration.isDragging)
                                        }
                                        return false
                                    }()

                                    Group {
#if compiler(>=6.2)
                                        if #available(iOS 26.0, macOS 26.0, *), style.liquidGlassThumb != .disabled {
                                            Color.clear
                                                .glassEffect(
                                                    isLiquidGlassActive ? .regular.interactive(true) : .identity,
                                                    in: shape
                                                )
                                                .overlay(
                                                    shape.fill(style.thumbFill).opacity(isLiquidGlassActive ? 0.0 : 1.0)
                                                )
                                                .transaction(value: isLiquidGlassActive) { transaction in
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
        guard configuration.colorCount > 1,
              let bounds = configuration.thumbMainAxisBounds,
              bounds.upperBound > bounds.lowerBound
        else {
            return configuration.value
        }

        let progress = Double((offset - bounds.lowerBound) / (bounds.upperBound - bounds.lowerBound))
        let clampedProgress = min(max(progress, 0.0), 1.0)
        let blockIndex = clampedProgress * Double(configuration.colorCount - 1)
        return (blockIndex + 0.5) / Double(configuration.colorCount)
    }

    /// Resolves the rounded-rectangle geometry for a `.colorOutline` thumb so
    /// corner radius transitions remain animatable.
    private func resolvedColorOutlineShape(
        lineWidth: CGFloat,
        padding: CGFloat,
        normalizedValue: Double? = nil
    ) -> UnevenRoundedRectangle {
        let colorCount = configuration.colorCount
        let value = normalizedValue ?? configuration.value
        let baseRadius = dimensions.sanitizedCornerRadius ?? (dimensions.resolvedTrackThickness(for: controlSize) / 2)
        let strokeWidth = ColorSliderDimensions.sanitized(style.thumbStroke?.lineWidth ?? lineWidth)
        let safePadding = ColorSliderDimensions.sanitized(padding)
        let radius = baseRadius + safePadding + (strokeWidth / 2)

        if colorCount <= 1 {
            return UnevenRoundedRectangle(
                topLeadingRadius: radius,
                bottomLeadingRadius: radius,
                bottomTrailingRadius: radius,
                topTrailingRadius: radius,
                style: .continuous
            )
        }

        // Morph the outer corners from rounded to sharp.
        let firstBlockMultiplier = max(0.0, min(1.0, 2.0 * (1.0 - (value * Double(colorCount)))))
        let lastBlockMultiplier = max(
            0.0, min(1.0, 2.0 * ((value * Double(colorCount)) - Double(colorCount - 1)))
        )

        let firstRadius = radius * firstBlockMultiplier
        let lastRadius = radius * lastBlockMultiplier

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
                cornerRadius: resolvedPreviewSize * ColorSliderDefaults.cornerRadiusMultiplier,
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
