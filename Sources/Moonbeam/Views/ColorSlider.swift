import SwiftUI

/// A customizable, interactive view that enables selection from a dynamically
/// generated spectrum or gradient.
@MainActor
public struct ColorSlider<Source: ColorSliderProvider, Preview: View>: View {
    /// The position of the slider, normalized to a range from 0.0 to 1.0.
    @Binding internal var value: Double

    /// The data source driving the slider's colors.
    internal var provider: Source

    private static var dragCoordinateSpace: NamedCoordinateSpace { .named("MoonbeamColorSliderDragSpace") }

    @State private var sliderState = ColorSliderState()
    @State private var measuredLength: CGFloat = 0
    @GestureState private var isGestureActive = false

    @Environment(\.self) private var environment
    @Environment(\.colorSliderStyle) private var style
    @Environment(\.colorSliderDimensions) private var dimensions
    @Environment(\.controlSize) private var controlSize
    @Environment(\.colorSliderDragMinimumDistance) private var minimumDragDistance
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorSliderAccessibilityStep) private var accessibilityStep
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.colorSliderPreviewPosition) private var previewPosition
    @Environment(\.colorSliderPreviewSpacing) private var previewSpacing
    @Environment(\.colorSliderPreviewVisibility) private var previewVisibility
    @Environment(\.colorSliderAccessibilityPositionVisibility) private var positionVisibility
    @Environment(\.colorSliderAccessibilityFormatter) private var accessibilityFormatter
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.colorSliderThumbStyle) private var thumbStyle
    @Environment(\.colorSliderThumbVisibility) private var thumbVisibility
    @Environment(\.colorSliderSnapsToColor) private var snapsToColor
    @Environment(\.colorSliderAllowsRubberBanding) private var allowsRubberBanding
    @Environment(\.colorSliderAllowsTapToSeek) private var allowsTapToSeek
    @Environment(\.colorSliderAllowsTrackScrubbing) private var allowsTrackScrubbing

    /// The layout orientation of the slider (`.horizontal` or `.vertical`).
    private var axis: Axis
    /// A callback invoked when editing begins (`true`) and ends (`false`).
    private var onEditingChanged: (Bool) -> Void
    /// An optional binding synchronized with the slider's resolved color.
    private var selection: Binding<Color>?
    /// The closure for building a custom floating color preview from the
    /// slider's resolved current color, if provided.
    private var previewBuilder: (@MainActor (Color) -> Preview)?

    /// Initializes a customizable color slider.
    ///
    /// Created by providing a data source such as `ColorSpectrum`,
    /// `ColorGradient` or `HardEdgeColors`.
    ///
    /// - Parameters:
    ///   - value: A binding to the slider's value within `bounds`.
    ///   - bounds: The range of valid values. Defaults to `0...1`.
    ///   - selection: An optional binding that receives the slider's resolved
    ///     color whenever the value or environment changes.
    ///   - provider: The source defining the color calculations and rendering.
    ///   - axis: The layout orientation of the slider (`.horizontal` or
    ///     `.vertical`). Defaults to `.horizontal`.
    ///   - onEditingChanged: A callback for when editing begins and ends.
    ///   - preview: A view builder that receives the slider's resolved current
    ///     color and creates a floating color preview.
    public init<V: BinaryFloatingPoint & Sendable>(
        value: Binding<V>,
        in bounds: ClosedRange<V> = 0...1,
        selection: Binding<Color>? = nil,
        provider: Source,
        axis: Axis = .horizontal,
        onEditingChanged: @escaping (Bool) -> Void = { _ in },
        @ViewBuilder preview: @escaping @MainActor (Color) -> Preview
    ) {
        self._value = Self.normalizedBinding(for: value, in: bounds)
        self.selection = selection
        self.provider = provider
        self.axis = axis
        self.onEditingChanged = onEditingChanged
        self.previewBuilder = preview
    }

    /// Internal initializer to support cross-file convenience initializers.
    internal init(
        value: Binding<Double>,
        selection: Binding<Color>?,
        provider: Source,
        axis: Axis,
        onEditingChanged: @escaping (Bool) -> Void,
        previewBuilder: (@MainActor (Color) -> Preview)?
    ) {
        self._value = value
        self.selection = selection
        self.provider = provider
        self.axis = axis
        self.onEditingChanged = onEditingChanged
        self.previewBuilder = previewBuilder
    }

    /// Converts a `value` between `bounds` and a clamped `0.0...1.0` `Double`
    /// binding.
    nonisolated internal static func normalizedBinding<V: BinaryFloatingPoint & Sendable>(
        for value: Binding<V>,
        in bounds: ClosedRange<V>
    ) -> Binding<Double> {
        let lower = Double(bounds.lowerBound)
        let upper = Double(bounds.upperBound)

        if lower == 0.0, upper == 1.0, let direct = value as? Binding<Double> {
            return direct
        }

        let span = upper - lower
        return Binding(
            get: {
                guard lower.isFinite, upper.isFinite, span > 0, span.isFinite else { return 0.0 }
                let normalized = (Double(value.wrappedValue) - lower) / span
                return ColorSliderLayout.clampedValue(normalized)
            },
            set: { newNormalized, transaction in
                guard lower.isFinite, upper.isFinite, span > 0, span.isFinite else { return }
                let clamped = ColorSliderLayout.clampedValue(newNormalized)
                let mapped = V(lower + clamped * span)
                value.transaction(transaction).wrappedValue = mapped
            }
        )
    }

    private var discreteColorCount: Int {
        if case .discrete(let colors) = provider.colorTrack {
            return colors.count
        }
        return 0
    }

    /// The resolved thumb style, defaulting to `.colorOutline()` for
    /// hard-edge sliders and `.standard` for continuous sliders.
    private var resolvedThumbStyle: ColorSliderThumbStyle {
        ColorSliderThumbStyle.resolved(thumbStyle, discreteColorCount: discreteColorCount)
    }

    private var isThumbHidden: Bool { thumbVisibility == .hidden }

    /// Whether boundary rubber banding is active, defaulting to `true` for
    /// visible `.colorOutline` thumbs on hard-edge sliders and `false`
    /// otherwise.
    private var resolvedAllowsRubberBanding: Bool {
        if let allowsRubberBanding { return allowsRubberBanding }
        guard !isThumbHidden else { return false }
        if case .colorOutline = resolvedThumbStyle, discreteColorCount > 0 { return true }
        return false
    }

    /// The cross-axis length of the slider's outer frame, clamped to at least
    /// the track thickness.
    private var resolvedCrossAxisLength: CGFloat {
        dimensions.resolvedCrossAxisLength(
            for: controlSize,
            thumbStyle: resolvedThumbStyle,
            thumbVisibility: thumbVisibility
        )
    }

    /// Whether the slider snaps to discrete color blocks. Defaults to `true`
    /// for `.colorOutline` hard-edge sliders, otherwise `false`.
    private var shouldSnapToColor: Bool {
        if let explicitlySet = snapsToColor { return explicitlySet }
        if case .colorOutline = resolvedThumbStyle, discreteColorCount > 0 { return true }
        return false
    }

    /// Whether tapping directly on the slider track jumps to that position.
    /// Defaults to `true` for hard-edge sliders and `false` otherwise.
    private var resolvedAllowsTapToSeek: Bool {
        Self.resolvedAllowsTapToSeek(allowsTapToSeek, discreteColorCount: discreteColorCount)
    }

    nonisolated internal static func resolvedAllowsTapToSeek(
        _ explicitValue: Bool?,
        discreteColorCount: Int
    ) -> Bool {
        explicitValue ?? (discreteColorCount > 0)
    }

    /// Whether touching down and dragging anywhere on the slider track scrubs
    /// continuously. Defaults to `true` when the thumb is hidden and `false`
    /// otherwise.
    private var resolvedAllowsTrackScrubbing: Bool {
        Self.resolvedAllowsTrackScrubbing(allowsTrackScrubbing, thumbVisibility: thumbVisibility)
    }

    nonisolated internal static func resolvedAllowsTrackScrubbing(
        _ explicitValue: Bool?,
        thumbVisibility: Visibility
    ) -> Bool {
        explicitValue ?? (thumbVisibility == .hidden)
    }

    /// Clamps `rawValue` to `0.0...1.0` and aligns it to the center of the
    /// corresponding discrete color block if `shouldSnapToColor` is true.
    private func resolvedTargetValue(for rawValue: Double, layout: ColorSliderLayout) -> Double {
        layout.snappedValue(for: rawValue, snapsToColor: shouldSnapToColor)
    }

    /// The color calculated from the current `liveColorPosition` on the
    /// slider.
    private func calculatedColor(layout: ColorSliderLayout) -> Color {
        provider.color(at: layout.liveNormalizedColorPosition, in: environment)
    }

    /// Resolves the floating color preview view, returning `nil` when hidden or
    /// when `Preview` is `EmptyView`.
    internal func resolvedPreview(
        currentColor: Color,
        dimensions: ColorSliderDimensions,
        visibility: Visibility = .automatic
    ) -> ColorSliderStyleConfiguration.Preview? {
        guard visibility != .hidden, Preview.self != EmptyView.self else { return nil }
        if let previewBuilder {
            return ColorSliderStyleConfiguration.Preview(previewBuilder(currentColor))
        }
        if Preview.self == ColorSliderPreview.self {
            return ColorSliderStyleConfiguration.Preview(
                ColorSliderPreview(
                    color: currentColor,
                    dimensions: dimensions
                )
            )
                }
        return nil
    }

    /// Calculates the discrete index of the slider (used to trigger haptics on
    /// hard-edge sliders).
    private func discreteIndex(layout: ColorSliderLayout) -> Int? {
        guard case .discrete(let colors) = provider.colorTrack, !colors.isEmpty else {
            return nil
        }

        let calculatedIndex = Int(Double(colors.count) * layout.liveNormalizedColorPosition)
        return max(0, min(colors.count - 1, calculatedIndex))
    }

    public var body: some View {
        let resolvedDimensions: ColorSliderDimensions = {
            var d = dimensions
            d.length = d.length ?? measuredLength
            return d
        }()

        let layout = ColorSliderLayout(
            state: sliderState,
            value: value,
            axis: axis,
            controlSize: controlSize,
            dimensions: resolvedDimensions,
            previewPosition: previewPosition,
            previewSpacing: previewSpacing,
            layoutDirection: layoutDirection,
            thumbStyle: resolvedThumbStyle,
            thumbVisibility: thumbVisibility,
            discreteColorCount: discreteColorCount,
            allowsRubberBanding: resolvedAllowsRubberBanding
        )

        let currentColor = calculatedColor(layout: layout)

        let configuration = ColorSliderStyleConfiguration(
            value: value,
            color: currentColor,
            isDragging: sliderState.isDragging,
            axis: axis,
            layoutDirection: layoutDirection,
            thumbStyle: resolvedThumbStyle,
            trackSize: layout.trackSize,
            thumbOffset: layout.thumbOffsetSize,
            thumbMainAxisOffset: layout.thumbOffset,
            thumbMainAxisBounds: layout.thumbMainAxisBounds,
            thumbSize: layout.thumbSize,
            allowsRubberBanding: resolvedAllowsRubberBanding,
            previewOffset: layout.previewOffsetSize,
            previewScaleAnchor: layout.previewScaleAnchor,
            discreteColorCount: discreteColorCount,
            track: ColorSliderStyleConfiguration.Track(
                applyingTrackInteraction(
                    to: TrackView(
                        provider: provider,
                        dimensions: resolvedDimensions,
                        axis: axis
                    ),
                    layout: layout
                )
            ),
            thumb: isThumbHidden
                ? ColorSliderStyleConfiguration.Thumb(EmptyView())
                : ColorSliderStyleConfiguration.Thumb(
                    ThumbView(
                        axis: axis,
                        resolvedThumbThickness: layout.resolvedThumbThickness,
                        resolvedThumbLength: layout.resolvedThumbLength
                    )
                    .gesture(
                        DragGesture(minimumDistance: minimumDragDistance, coordinateSpace: Self.dragCoordinateSpace)
                            .updating($isGestureActive) { _, state, _ in
                                state = true
                            }
                            .onChanged { onDragChanged($0, layout: layout) }
                            .onEnded { onDragEnded($0, layout: layout) }
                    )
                ),
            preview: resolvedPreview(
                currentColor: currentColor,
                dimensions: resolvedDimensions,
                visibility: previewVisibility
            )
        )

        let trackHitWidth: CGFloat = axis == .horizontal
            ? layout.resolvedLength
            : max(resolvedCrossAxisLength, ColorSliderDefaults.minimumTouchTarget)
        let trackHitHeight: CGFloat = axis == .horizontal
            ? max(resolvedCrossAxisLength, ColorSliderDefaults.minimumTouchTarget)
            : layout.resolvedLength

        style.makeBodyErased(configuration: configuration)
            .background {
                if resolvedAllowsTrackScrubbing || resolvedAllowsTapToSeek {
                    applyingTrackInteraction(
                        to: Color.clear.frame(width: trackHitWidth, height: trackHitHeight),
                        layout: layout
                    )
                }
            }
            .coordinateSpace(Self.dragCoordinateSpace)
            .transaction(value: value) { transaction in
                if sliderState.isDragging || reduceMotion {
                    transaction.animation = nil
                }
            }
            .onChange(of: currentColor, initial: true) { _, newColor in
                if let selection, selection.wrappedValue != newColor {
                    selection.wrappedValue = newColor
                }
            }
            .onChange(of: isGestureActive) { _, isActive in
                if !isActive, sliderState.isDragging {
                    onDragCancelled(layout: layout)
                }
            }
            .onDisappear {
                guard sliderState.isDragging else { return }
                sliderState.finalizeDrag()
                value = resolvedTargetValue(for: value, layout: layout)
                onEditingChanged(false)
            }
            .opacity(isEnabled ? 1.0 : 0.5)
            .grayscale(isEnabled ? 0.0 : 0.99)
            .sensoryFeedback(.selection, trigger: discreteIndex(layout: layout))
            .accessibilityElement(children: .ignore)
            .accessibilityValue(
                Text(
                    Self.formattedAccessibilityValue(
                        value: value,
                        colorName: provider.accessibilityColorName(at: value),
                        discreteColorCount: discreteColorCount,
                        positionVisibility: positionVisibility,
                        formatter: accessibilityFormatter
                    )
                )
            )
            .accessibilityAdjustableAction(accessibilityAdjust)
            .accessibilityLabel(Text(Self.defaultAccessibilityLabel))
            .frame(
                width: axis == .vertical ? resolvedCrossAxisLength : dimensions.sanitizedLength,
                height: axis == .horizontal ? resolvedCrossAxisLength : dimensions.sanitizedLength
            )
            .frame(
                maxWidth: axis == .horizontal && dimensions.length == nil ? .infinity : nil,
                maxHeight: axis == .vertical && dimensions.length == nil ? .infinity : nil
            )
            .onGeometryChange(for: CGFloat.self) { [axis] proxy in
                axis == .horizontal ? proxy.size.width : proxy.size.height
            } action: { newLength in
                measuredLength = newLength
            }
            .focusable(isEnabled)
            .onKeyPress(keys: [.leftArrow, .rightArrow, .upArrow, .downArrow, .home, .end]) { press in
                handleKeyPress(press)
            }
    }

    private var resolvedAnimation: Animation? {
        reduceMotion ? nil : ColorSliderDefaults.animation
    }

    private func isOutOfBounds(in layout: ColorSliderLayout) -> Bool {
        guard let bounds = layout.thumbMainAxisBounds else { return false }
        return layout.liveThumbPosition < bounds.lowerBound
            || layout.liveThumbPosition > bounds.upperBound
    }

    private func settleAnimation(
        initialVelocity: Double? = nil,
        allowsOvershoot: Bool = true
    ) -> Animation? {
        guard !reduceMotion else { return nil }
        guard initialVelocity != nil || resolvedAllowsRubberBanding else {
            return ColorSliderDefaults.animation
        }

        guard allowsOvershoot else {
            return .spring(ColorSliderDefaults.boundaryReleaseSpring)
        }

        if let initialVelocity {
            return .interpolatingSpring(
                ColorSliderDefaults.settleSpring,
                initialVelocity: initialVelocity
            )
        }
        return .spring(ColorSliderDefaults.settleSpring)
    }

    private func mainAxisTranslation(
        for translation: CGSize,
        layout: ColorSliderLayout
    ) -> CGFloat {
        let horizontal = layout.layoutDirection == .rightToLeft
            ? -translation.width
            : translation.width
        return axis == .horizontal ? horizontal : -translation.height
    }

    /// Updates the view's state when the position of the thumb `DragGesture`
    /// changes.
    ///
    /// - Parameters:
    ///   - dragValue: The current value of the `DragGesture`.
    ///   - layout: The layout context describing the dimensions of the active render pass.
    private func onDragChanged(_ dragValue: DragGesture.Value, layout: ColorSliderLayout) {
        let translation = mainAxisTranslation(for: dragValue.translation, layout: layout)

        if !sliderState.isDragging {
            onEditingChanged(true)
            withAnimation(resolvedAnimation) { sliderState.isDragging = true }
        }

        sliderState.updateDrag(translation: translation, currentValue: value)
        self.value = layout.normalizedValue(for: sliderState)
    }

    /// Finalizes the active drag gesture and animates the thumb to its resting
    /// position.
    private func onDragEnded(_ dragValue: DragGesture.Value, layout: ColorSliderLayout) {
        let targetValue = resolvedTargetValue(for: value, layout: layout)
        let allowsOvershoot = !isOutOfBounds(in: layout)

        let normalizedVelocity: Double? = {
            guard !reduceMotion, allowsOvershoot else { return nil }

            let horizontalVelocity = layout.layoutDirection == .rightToLeft
                ? -dragValue.velocity.width
                : dragValue.velocity.width
            let axisVelocity = axis == .horizontal ? horizontalVelocity : -dragValue.velocity.height

            let targetThumbPosition = layout.thumbPosition(for: targetValue)
            let distancePoints = targetThumbPosition - layout.liveThumbPosition
            guard abs(distancePoints) >= 1.0 else { return nil }

            let maxVelocity = ColorSliderDefaults.maxReleaseInitialVelocity
            return max(-maxVelocity, min(maxVelocity, Double(axisVelocity / distancePoints)))
        }()

        let releaseAnimation = settleAnimation(
            initialVelocity: normalizedVelocity,
            allowsOvershoot: allowsOvershoot
        )

        withAnimation(releaseAnimation) {
            sliderState.finalizeDrag()
            value = targetValue
        }
        onEditingChanged(false)
    }

    /// Resets drag state if the system interrupts or cancels an active drag
    /// before `onEnded` fires.
    private func onDragCancelled(layout: ColorSliderLayout) {
        let targetValue = resolvedTargetValue(for: value, layout: layout)
        let allowsOvershoot = !isOutOfBounds(in: layout)
        let cancelAnimation = settleAnimation(allowsOvershoot: allowsOvershoot)
        withAnimation(cancelAnimation) {
            sliderState.finalizeDrag()
            value = targetValue
        }
        onEditingChanged(false)
    }

    /// Attaches track scrubbing and tap-to-seek gestures to a track surface or
    /// hit target.
    private func applyingTrackInteraction<Content: View>(
        to content: Content,
        layout: ColorSliderLayout
    ) -> some View {
        let enablesTrackTap = resolvedAllowsTapToSeek
            && (!resolvedAllowsTrackScrubbing || minimumDragDistance > 0)

        return content
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: minimumDragDistance, coordinateSpace: .local)
                    .updating($isGestureActive) { _, state, _ in
                        state = true
                    }
                    .onChanged { onTrackDragChanged($0, layout: layout) }
                    .onEnded { onDragEnded($0, layout: layout) },
                including: resolvedAllowsTrackScrubbing ? .all : .none
            )
            .gesture(
                SpatialTapGesture(coordinateSpace: .local)
                    .onEnded { onTrackTapped($0.location, layout: layout) },
                including: enablesTrackTap ? .all : .none
            )
    }

    /// Jumps to the initial touch-down track coordinate and tracks live
    /// scrubbing movement when track scrubbing is enabled.
    private func onTrackDragChanged(_ dragValue: DragGesture.Value, layout: ColorSliderLayout) {
        let translation = mainAxisTranslation(for: dragValue.translation, layout: layout)

        if !sliderState.isDragging {
            onEditingChanged(true)
        }

        let startValue = sliderState.dragStartValue
            ?? layout.normalizedValue(forTrackLocation: dragValue.startLocation)
        sliderState.updateDrag(translation: translation, currentValue: startValue)
        self.value = layout.normalizedValue(for: sliderState)
    }

    /// Moves the slider to the tapped track coordinate when tap-to-seek is
    /// active.
    private func onTrackTapped(_ location: CGPoint, layout: ColorSliderLayout) {
        guard !sliderState.isDragging else { return }

        let rawValue = layout.normalizedValue(forTrackLocation: location)
        commitValue(resolvedTargetValue(for: rawValue, layout: layout))
    }

    nonisolated internal static func keyPressAction(
        for key: KeyEquivalent,
        layoutDirection: LayoutDirection,
        isEnabled: Bool
    ) -> ColorSliderKeyAction? {
        guard isEnabled else { return nil }
        let isRTL = layoutDirection == .rightToLeft

        switch key {
        case .leftArrow: return .step(isRTL ? 1 : -1)
        case .rightArrow: return .step(isRTL ? -1 : 1)
        case .downArrow: return .step(-1)
        case .upArrow: return .step(1)
        case .home: return .jumpToBoundary(0.0)
        case .end: return .jumpToBoundary(1.0)
        default: return nil
        }
    }

    nonisolated internal static func stepValue(
        from value: Double,
        by steps: Int,
        stepSize: Double,
        discreteColorCount: Int,
        shouldSnapToColor: Bool
    ) -> Double {
        let clamped = ColorSliderLayout.clampedValue(value)
        if shouldSnapToColor, discreteColorCount > 0 {
            let currentIndex = min(max(0, Int(clamped * Double(discreteColorCount))), discreteColorCount - 1)
            let nextIndex = min(max(0, currentIndex + steps), discreteColorCount - 1)
            return (Double(nextIndex) + 0.5) / Double(discreteColorCount)
        }
        let validStep = stepSize.isFinite ? abs(stepSize) : ColorSliderDefaults.accessibilityStep
        return ColorSliderLayout.clampedValue(clamped + (Double(steps) * validStep))
    }

    nonisolated internal static func jumpToBoundary(
        _ boundary: Double,
        discreteColorCount: Int,
        shouldSnapToColor: Bool
    ) -> Double {
        let clamped = ColorSliderLayout.clampedValue(boundary)
        if shouldSnapToColor, discreteColorCount > 0 {
            let index = clamped <= 0.0 ? 0 : (discreteColorCount - 1)
            return (Double(index) + 0.5) / Double(discreteColorCount)
        }
        return clamped
    }

    private func commitValue(_ targetValue: Double) {
        onEditingChanged(true)
        withAnimation(settleAnimation()) {
            value = targetValue
        }
        onEditingChanged(false)
    }

    private func stepValue(by steps: Int) {
        commitValue(
            Self.stepValue(
                from: value,
                by: steps,
                stepSize: accessibilityStep,
                discreteColorCount: discreteColorCount,
                shouldSnapToColor: shouldSnapToColor
            )
        )
    }

    private func jumpToBoundary(_ boundary: Double) {
        commitValue(
            Self.jumpToBoundary(
                boundary,
                discreteColorCount: discreteColorCount,
                shouldSnapToColor: shouldSnapToColor
            )
        )
    }

    private func handleKeyPress(_ press: KeyPress) -> KeyPress.Result {
        guard let action = Self.keyPressAction(
            for: press.key,
            layoutDirection: layoutDirection,
            isEnabled: isEnabled
        ) else {
            return .ignored
        }

        switch action {
        case .step(let steps):
            stepValue(by: steps)
        case .jumpToBoundary(let boundary):
            jumpToBoundary(boundary)
        }
        return .handled
    }

    private func accessibilityAdjust(direction: AccessibilityAdjustmentDirection) {
        stepValue(by: direction == .increment ? 1 : -1)
    }

    nonisolated internal static var defaultAccessibilityLabel: String {
        ColorSpectrum.AccessibilityStrings.localized(
            "moonbeam.accessibility.label",
            defaultValue: "Color Slider"
        )
    }

    nonisolated internal static func formattedAccessibilityValue(
        value: Double,
        colorName: String?,
        discreteColorCount: Int,
        positionVisibility: Visibility,
        formatter: (@Sendable (Double, String?) -> String)?
    ) -> String {
        if let formatter {
            return formatter(value, colorName)
        }

        if positionVisibility == .hidden {
            return colorName ?? ""
        }

        let clamped = ColorSliderLayout.clampedValue(value)
        let positionDescription: String
        if discreteColorCount > 0 {
            let index = min(max(0, Int(clamped * Double(discreteColorCount))), discreteColorCount - 1)
            let format = ColorSpectrum.AccessibilityStrings.localized(
                "moonbeam.format.slider_position",
                defaultValue: "%1$lld of %2$lld"
            )
            positionDescription = String(format: format, Int64(index + 1), Int64(discreteColorCount))
        } else {
            positionDescription = clamped.formatted(.percent)
        }

        if let colorName {
            let format = ColorSpectrum.AccessibilityStrings.localized(
                "moonbeam.format.slider_value",
                defaultValue: "%1$@, %2$@"
            )
            return String(format: format, colorName, positionDescription)
        }
        return positionDescription
    }
}

internal enum ColorSliderKeyAction: Equatable, Sendable {
    case step(Int)
    case jumpToBoundary(Double)
}
