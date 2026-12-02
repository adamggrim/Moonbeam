import SwiftUI

/// The default style applied to a color slider.
///
/// This style includes a Liquid Glass slider thumb (on supported platforms),
/// rounded geometry and a floating color preview.
public struct DefaultColorSliderStyle: ColorSliderStyle {
    /// The shape of the slider track.
    public var trackShape: AnyShape?
    /// The stroke applied to the slider track.
    public var trackStroke: ShapeStroke?
    /// The shadow applied to the slider track.
    public var trackShadow: ShapeShadow?
    /// The shape of the draggable thumb.
    public var thumbShape: AnyShape?
    /// The fill style of the draggable thumb.
    public var thumbFill: AnyShapeStyle
    /// The stroke styling applied to the draggable thumb.
    public var thumbStroke: ShapeStroke?
    /// The shadow applied to the draggable thumb.
    public var thumbShadow: ShapeShadow?
    /// Determines when to render the draggable thumb with Liquid Glass.
    public var liquidGlassThumb: LiquidGlassThumb
    /// The shape applied to the floating color preview.
    public var previewShape: AnyShape?
    /// The stroke styling applied to the floating color preview.
    public var previewStroke: ShapeStroke?
    /// The shadow applied to the floating color preview.
    public var previewShadow: ShapeShadow?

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
        trackStroke: ShapeStroke? = nil,
        trackShadow: ShapeShadow? = nil,
        thumbShape: AnyShape? = nil,
        thumbFill: AnyShapeStyle = AnyShapeStyle(.white),
        thumbStroke: ShapeStroke? = nil,
        thumbShadow: ShapeShadow? = ShapeShadow(),
        liquidGlassThumb: LiquidGlassThumb = .dragging,
        previewShape: AnyShape? = nil,
        previewStroke: ShapeStroke? = nil,
        previewShadow: ShapeShadow? = ShapeShadow()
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
        copy.trackStroke = ShapeStroke(style, lineWidth: lineWidth)
        return copy
    }

    /// Sets or removes the stroke applied to the slider track.
    func trackStroke(_ stroke: ShapeStroke?) -> Self {
        var copy = self
        copy.trackStroke = stroke
        return copy
    }

    /// Sets or removes the shadow applied to the slider track.
    func trackShadow(_ shadow: ShapeShadow?) -> Self {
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
        copy.thumbStroke = ShapeStroke(style, lineWidth: lineWidth)
        return copy
    }

    /// Sets or removes the stroke applied to the draggable thumb.
    func thumbStroke(_ stroke: ShapeStroke?) -> Self {
        var copy = self
        copy.thumbStroke = stroke
        return copy
    }

    /// Sets or removes the shadow applied to the draggable thumb.
    func thumbShadow(_ shadow: ShapeShadow?) -> Self {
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
        copy.previewStroke = ShapeStroke(style, lineWidth: lineWidth)
        return copy
    }

    /// Sets or removes the stroke applied to the floating color preview.
    func previewStroke(_ stroke: ShapeStroke?) -> Self {
        var copy = self
        copy.previewStroke = stroke
        return copy
    }

    /// Sets or removes the shadow applied to the floating color preview.
    func previewShadow(_ shadow: ShapeShadow?) -> Self {
        var copy = self
        copy.previewShadow = shadow
        return copy
    }
}

private struct DefaultColorSliderStyleView: View {
    let style: DefaultColorSliderStyle
    let configuration: ColorSliderStyleConfiguration

    @Environment(\.colorSliderDimensions) private var dimensions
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

            configuration.thumb
                .overlay {
                    Color.clear
                        .frame(width: configuration.thumbSize.width, height: configuration.thumbSize.height)
                        .modifier(
                            SquashThumbModifier(
                                mainAxisOffset: configuration.thumbMainAxisOffset,
                                bounds: configuration.thumbMainAxisBounds,
                                thumbSize: configuration.thumbSize,
                                axis: configuration.axis,
                                maxSquash: configuration.rubberBanding ? ColorSliderDefaults.maxSquashFraction : 0
                            ) { squashedSize in
                                let dynamicScale: CGFloat = configuration.isDragging ? dimensions.thumbDragScale : 1.0

                                Group {
                                    switch configuration.thumbStyle {
                                    case .colorOutline(let lineWidth, let padding):
                                        let strokeStyle = style.thumbStroke?.style ?? style.thumbFill
                                        let strokeWidth = style.thumbStroke?.lineWidth ?? lineWidth
                                        if let customShape = style.thumbShape {
                                            customShape.stroke(strokeStyle, lineWidth: strokeWidth)
                                        } else {
                                            resolvedColorOutlineShape(lineWidth: lineWidth, padding: padding)
                                                .stroke(strokeStyle, lineWidth: strokeWidth)
                                                .transaction(value: configuration.value) { transaction in
                                                    if configuration.isDragging || reduceMotion {
                                                        transaction.animation = nil
                                                    } else {
                                                        transaction.animation = resolvedAnimation
                                                    }
                                                }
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
                                                        isLiquidGlassActive ? .regular.interactive(true) : .identity, in: shape
                                                    )
                                                    .overlay(shape.fill(style.thumbFill).opacity(isLiquidGlassActive ? 0.0 : 1.0))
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
                                .scaleEffect(dynamicScale)
                                .transaction(value: configuration.isDragging) { transaction in
                                    if resolvedAnimation == nil {
                                        transaction.animation = nil
                                    } else if configuration.isDragging {
                                        transaction.animation = resolvedAnimation
                                    }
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
                        .transaction(value: configuration.thumbMainAxisOffset) { transaction in
                            transaction.animation = configuration.thumbMomentumAnimation
                        }
                }
#if !os(macOS)
                .contentShape(.hoverEffect, resolvedThumbShape)
                .hoverEffect()
#endif
                .modifier(
                    ThumbPositionModifier(
                        mainAxisOffset: configuration.thumbMainAxisOffset,
                        bounds: configuration.thumbMainAxisBounds,
                        axis: configuration.axis,
                        layoutDirection: configuration.layoutDirection,
                        clampsToBounds: configuration.rubberBanding
                    )
                )

            configuration.preview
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
                            (!configuration.isDragging) ? dimensions.previewHiddenScale : 1.0,
                            anchor: configuration.previewScaleAnchor
                        )
                        .opacity((!configuration.isDragging) ? 0.0 : 1.0)
                }
                .allowsHitTesting(false)
                .offset(configuration.previewOffset)
        }
    }

    private var resolvedTrackShape: AnyShape {
        if let shape = style.trackShape { return shape }
        if let radius = dimensions.cornerRadius {
            return AnyShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        } else {
            return AnyShape(Capsule(style: .continuous))
        }
    }

    /// Resolves the rounded-rectangle geometry for a `.colorOutline` thumb so
    /// corner radius transitions remain animatable.
    private func resolvedColorOutlineShape(
        lineWidth: CGFloat,
        padding: CGFloat
    ) -> UnevenRoundedRectangle {
        let colorCount = configuration.colorCount
        let baseRadius = dimensions.cornerRadius ?? (dimensions.resolvedTrackThickness(for: controlSize) / 2)
        let strokeWidth = style.thumbStroke?.lineWidth ?? lineWidth
        let radius = baseRadius + padding + (strokeWidth / 2)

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
        let firstBlockMultiplier = max(0.0, min(1.0, 2.0 * (1.0 - (configuration.value * Double(colorCount)))))
        let lastBlockMultiplier = max(
            0.0, min(1.0, 2.0 * ((configuration.value * Double(colorCount)) - Double(colorCount - 1)))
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

    private var resolvedPreviewShape: AnyShape {
        if let shape = style.previewShape { return shape }
        let size = dimensions.previewSize ?? ColorSliderDefaults.previewSize(for: controlSize)
        return AnyShape(
            RoundedRectangle(cornerRadius: size * ColorSliderDefaults.cornerRadiusMultiplier, style: .continuous)
        )
    }
}

private struct ThumbPositionModifier: ViewModifier, Animatable {
    var mainAxisOffset: CGFloat
    let bounds: ClosedRange<CGFloat>?
    let axis: Axis
    let layoutDirection: LayoutDirection
    let clampsToBounds: Bool

    nonisolated var animatableData: CGFloat {
        get { mainAxisOffset }
        set { mainAxisOffset = newValue }
    }

    private var resolvedOffset: CGFloat {
        guard clampsToBounds, let bounds else { return mainAxisOffset }
        return min(max(mainAxisOffset, bounds.lowerBound), bounds.upperBound)
    }

    func body(content: Content) -> some View {
        let offset = resolvedOffset
        let isRTL = layoutDirection == .rightToLeft
        let xOffset = axis == .horizontal ? (isRTL ? -offset : offset) : 0
        let yOffset = axis == .horizontal ? 0 : -offset

        content.offset(x: xOffset, y: yOffset)
    }
}

private struct SquashThumbModifier<Visual: View>: ViewModifier, Animatable {
    var mainAxisOffset: CGFloat
    let bounds: ClosedRange<CGFloat>?
    let thumbSize: CGSize
    let axis: Axis
    let maxSquash: CGFloat
    @ViewBuilder let visual: @MainActor (CGSize) -> Visual

    nonisolated var animatableData: CGFloat {
        get { mainAxisOffset }
        set { mainAxisOffset = newValue }
    }

    private var squashState: (squashedSize: CGSize, alignment: Alignment) {
        let restingMain = axis == .horizontal ? thumbSize.width : thumbSize.height
        let restingCross = axis == .horizontal ? thumbSize.height : thumbSize.width

        guard let bounds, maxSquash > 0, restingMain > 0, restingCross > 0 else {
            return (thumbSize, .center)
        }

        let overflow: CGFloat
        let alignment: Alignment

        if mainAxisOffset < bounds.lowerBound {
            overflow = bounds.lowerBound - mainAxisOffset
            alignment = axis == .horizontal ? .leading : .bottom
        } else if mainAxisOffset > bounds.upperBound {
            overflow = mainAxisOffset - bounds.upperBound
            alignment = axis == .horizontal ? .trailing : .top
        } else {
            return (thumbSize, .center)
        }

        let maxDelta = restingMain * maxSquash
        let delta = ColorSliderLayout.rubberBandOffset(
            overflow,
            limit: maxDelta,
            resistance: 1.0
        )
        let mainScale = max(0.01, 1.0 - (delta / restingMain))
        let crossScale = 1.0 / mainScale

        let squashedMain = restingMain * mainScale
        let squashedCross = restingCross * crossScale
        let squashedSize = axis == .horizontal
            ? CGSize(width: squashedMain, height: squashedCross)
            : CGSize(width: squashedCross, height: squashedMain)

        return (squashedSize, alignment)
    }

    func body(content: Content) -> some View {
        let state = squashState

        content
            .overlay(alignment: state.alignment) {
                visual(state.squashedSize)
            }
    }
}

public extension ColorSliderStyle where Self == DefaultColorSliderStyle {
    static var automatic: DefaultColorSliderStyle { DefaultColorSliderStyle() }
}
