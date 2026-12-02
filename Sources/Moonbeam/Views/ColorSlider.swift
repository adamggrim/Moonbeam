import SwiftUI

/// A customizable, interactive view that enables selection from a dynamically
/// generated spectrum or gradient.
@MainActor
public struct ColorSlider<Source: ColorProvider, Preview: View>: View {
    /// The position of the slider, normalized to a range from 0.0 to 1.0.
    ///
    /// This is the slider's single source of truth.
    @Binding public var value: Double

    /// The data source driving the slider's colors.
    public var colorProvider: Source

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
    @Environment(\.colorSliderAccessibilityPercentageHidden) private var hidePercentage
    @Environment(\.colorSliderAccessibilityFormatter) private var accessibilityFormatter
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.colorSliderThumbStyle) private var thumbStyle
    @Environment(\.colorSliderSnapsToColor) private var snapsToColor
    @Environment(\.colorSliderRubberBanding) private var rubberBanding
    @Environment(\.colorSliderTapToSeek) private var tapToSeek

    /// A localized string key used for VoiceOver accessibility.
    public var label: LocalizedStringKey
    /// The layout orientation of the slider (`.horizontal` or `.vertical`).
    public var axis: Axis
    /// A callback invoked when editing begins (`true`) and ends (`false`).
    public var onEditingChanged: (Bool) -> Void
    /// Whether the slider displays a floating color preview.
    public var preview: Preview?

    /// Initializes a customizable color slider.
    ///
    /// Created by providing a data source such as `Spectrum<ColorSpace>`,
    /// `ColorGradient` or `HardEdgeColors`.
    ///
    /// - Parameters:
    ///   - value: A binding to the slider's normalized position (0.0 to 1.0).
    ///   - colorProvider: The source defining the color calculations and
    ///     rendering.
    ///   - label: A localized string key used for VoiceOver accessibility.
    ///     Defaults to "Color Slider".
    ///   - axis: The layout orientation of the slider (`.horizontal` or
    ///     `.vertical`). Defaults to `.horizontal`.
    ///   - onEditingChanged: A callback for when editing begins and ends.
    ///   - preview: A view builder that creates a floating color preview.
    public init(
        value: Binding<Double>,
        colorProvider: Source,
        label: LocalizedStringKey = "Color Slider",
        axis: Axis = .horizontal,
        onEditingChanged: @escaping (Bool) -> Void = { _ in },
        @ViewBuilder preview: () -> Preview
    ) {
        self._value = value
        self.colorProvider = colorProvider
        self.label = label
        self.axis = axis
        self.onEditingChanged = onEditingChanged
        self.preview = preview()
    }

    /// Internal initializer to support cross-file convenience initializers.
    internal init(
        value: Binding<Double>,
        colorProvider: Source,
        label: LocalizedStringKey,
        axis: Axis,
        onEditingChanged: @escaping (Bool) -> Void,
        previewView: Preview?
    ) {
        self._value = value
        self.colorProvider = colorProvider
        self.label = label
        self.axis = axis
        self.onEditingChanged = onEditingChanged
        self.preview = previewView
    }

    private var colorCount: Int {
        if case .array(let colors) = colorProvider.colorSource {
            return colors.count
        }
        return 0
    }

    /// The resolved thumb style, defaulting to `.colorOutline()` for
    /// hard-edge sliders and `.standard` for continuous sliders.
    private var resolvedThumbStyle: ColorSliderThumbStyle {
        ColorSliderThumbStyle.resolved(thumbStyle, colorCount: colorCount)
    }

    /// Whether boundary rubber banding is active, defaulting to `true` for
    /// `.colorOutline` thumbs on hard-edge sliders and `false` otherwise.
    private var resolvedRubberBanding: Bool {
        if let rubberBanding { return rubberBanding }
        if case .colorOutline = resolvedThumbStyle, colorCount > 0 { return true }
        return false
    }

    /// The cross-axis length of the slider's outer frame, clamped to at least
    /// the track thickness.
    private var resolvedCrossAxisLength: CGFloat {
        dimensions.resolvedCrossAxisLength(for: controlSize, thumbStyle: resolvedThumbStyle)
    }

    /// Whether the slider snaps to discrete color blocks. Defaults to `true`
    /// for `.colorOutline` hard-edge sliders, otherwise `false`.
    private var shouldSnapToColor: Bool {
        if let explicitlySet = snapsToColor { return explicitlySet }
        if case .colorOutline = resolvedThumbStyle, colorCount > 0 { return true }
        return false
    }

    /// Clamps `rawValue` to `0.0...1.0` and aligns it to the center of the
    /// corresponding discrete color block if `shouldSnapToColor` is true.
    private func resolvedTargetValue(for rawValue: Double, layout: ColorSliderLayout) -> Double {
        layout.snappedValue(for: rawValue, snapsToColor: shouldSnapToColor)
    }

    /// The color calculated from the current `liveColorPosition` on the
    /// slider.
    private func calculatedColor(layout: ColorSliderLayout) -> Color {
        let nonZeroLength = layout.resolvedLength > 0 ? layout.resolvedLength : 0.001
        let normalizedPosition = Double(layout.liveColorPosition / nonZeroLength)
        return colorProvider.color(at: normalizedPosition, in: environment)
    }

    /// Calculates the discrete index of the slider (used to trigger haptics on
    /// hard-edge sliders).
    private func discreteIndex(layout: ColorSliderLayout) -> Int? {
        let source = colorProvider.colorSource

        switch source {
        case .array(let colors) where !colors.isEmpty:
            let length: CGFloat = layout.resolvedLength
            let nonZeroLength: CGFloat = length > 0 ? length : 0.001

            let position: CGFloat = layout.liveColorPosition
            let rawRatio: CGFloat = position / nonZeroLength
            let clampedRatio: CGFloat = max(0.0, min(1.0, rawRatio))

            let colorCount: CGFloat = CGFloat(colors.count)
            let calculatedIndex: Int = Int(colorCount * clampedRatio)

            let maxIndex: Int = colors.count - 1
            return max(0, min(maxIndex, calculatedIndex))

        default:
            return nil
        }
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
            colorCount: colorCount,
            rubberBanding: resolvedRubberBanding
        )

        let currentColor = calculatedColor(layout: layout)

        let configuration = ColorSliderStyleConfiguration(
            value: value,
            color: currentColor,
            isDragging: sliderState.isDragging,
            axis: axis,
            layoutDirection: layoutDirection,
            thumbStyle: resolvedThumbStyle,
            thumbOffset: layout.thumbOffsetSize,
            thumbMainAxisOffset: layout.thumbOffset,
            thumbMainAxisBounds: layout.thumbMainAxisBounds,
            thumbSize: layout.thumbSize,
            rubberBanding: resolvedRubberBanding,
            previewOffset: layout.previewOffsetSize,
            previewScaleAnchor: layout.previewScaleAnchor,
            colorCount: colorCount,
            track: ColorSliderStyleConfiguration.Track(
                TrackView(
                    colorProvider: colorProvider,
                    dimensions: resolvedDimensions,
                    axis: axis
                )
                .contentShape(Rectangle())
                .gesture(
                    SpatialTapGesture(coordinateSpace: .local)
                        .onEnded { onTrackTapped($0.location, layout: layout) },
                    including: (tapToSeek && minimumDragDistance > 0) ? .all : .none
                )
                .highPriorityGesture(
                    DragGesture(minimumDistance: minimumDragDistance, coordinateSpace: .local)
                        .updating($isGestureActive) { _, state, _ in
                            state = true
                        }
                        .onChanged { onTrackDragChanged($0, layout: layout) }
                        .onEnded { onDragEnded($0, layout: layout) },
                    including: tapToSeek ? .all : .none
                )
            ),
            thumb: ColorSliderStyleConfiguration.Thumb(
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
            preview: ColorSliderStyleConfiguration.Preview(
                Group {
                    if let preview {
                        preview
                    } else if Preview.self == ColorPreviewView.self {
                        ColorPreviewView(
                            currentColor: currentColor,
                            dimensions: resolvedDimensions
                        )
                    }
                }
            )
        )

        style(configuration)
            .coordinateSpace(Self.dragCoordinateSpace)
            .transaction(value: value) { transaction in
                if sliderState.isScrubbing || reduceMotion {
                    transaction.animation = nil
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
                        colorName: colorProvider.accessibilityColorName(for: value),
                        colorCount: colorCount,
                        hidePercentage: hidePercentage,
                        formatter: accessibilityFormatter
                    )
                )
            )
            .accessibilityAdjustableAction(accessibilityAdjust)
            .accessibilityLabel(label)
            .frame(
                width: axis == .vertical ? resolvedCrossAxisLength : dimensions.length,
                height: axis == .horizontal ? resolvedCrossAxisLength : dimensions.length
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
        guard initialVelocity != nil || resolvedRubberBanding else {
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

    /// Handles unified track touch-down seeking and the transition into 1:1
    /// dragging when `tapToSeek` is enabled.
    private func onTrackDragChanged(_ dragValue: DragGesture.Value, layout: ColorSliderLayout) {
        let translation = mainAxisTranslation(for: dragValue.translation, layout: layout)

        if !sliderState.isDragging {
            onEditingChanged(true)
            let startValue = layout.normalizedValue(forTrackLocation: dragValue.startLocation)
            let seekValue = resolvedTargetValue(for: startValue, layout: layout)

            if abs(translation) >= ColorSliderDefaults.trackDragSlop {
                withAnimation(resolvedAnimation) {
                    sliderState.updateDrag(translation: translation, currentValue: startValue)
                }
                self.value = layout.normalizedValue(for: sliderState)
            } else {
                withAnimation(settleAnimation()) {
                    sliderState.beginTrackSeek(at: seekValue)
                    self.value = seekValue
                }
            }
            return
        }

        if sliderState.updateTrackDrag(translation: translation, slop: ColorSliderDefaults.trackDragSlop) {
            self.value = layout.normalizedValue(for: sliderState)
        }
    }

    /// Finalizes the active drag gesture and animates the thumb to its resting
    /// position.
    private func onDragEnded(_ dragValue: DragGesture.Value, layout: ColorSliderLayout) {
        let wasScrubbing = sliderState.isScrubbing
        let targetValue = resolvedTargetValue(for: value, layout: layout)
        let allowsOvershoot = !isOutOfBounds(in: layout)

        let normalizedVelocity: Double? = {
            guard !reduceMotion, wasScrubbing, allowsOvershoot else { return nil }

            let horizontalVelocity = layout.layoutDirection == .rightToLeft
                ? -dragValue.velocity.width
                : dragValue.velocity.width
            let axisVelocity = axis == .horizontal ? horizontalVelocity : -dragValue.velocity.height

            let targetThumbPosition = layout.thumbPosition(for: targetValue)
            let distancePoints = targetThumbPosition - layout.liveThumbPosition
            let maxVelocity = ColorSliderDefaults.maxReleaseInitialVelocity

            if abs(distancePoints) >= 1.0 {
                return max(-maxVelocity, min(maxVelocity, Double(axisVelocity / distancePoints)))
            } else {
                return min(
                    maxVelocity,
                    Double(abs(axisVelocity) / ColorSliderDefaults.releaseVelocityScaleDistance)
                )
            }
        }()

        let releaseAnimation = wasScrubbing
            ? settleAnimation(
                initialVelocity: normalizedVelocity,
                allowsOvershoot: allowsOvershoot
            )
            : resolvedAnimation

        withAnimation(releaseAnimation) {
            sliderState.finalizeDrag()
            value = targetValue
        }
        onEditingChanged(false)
    }

    /// Resets drag state if the system interrupts or cancels an active drag
    /// before `onEnded` fires.
    private func onDragCancelled(layout: ColorSliderLayout) {
        let wasScrubbing = sliderState.isScrubbing
        let targetValue = resolvedTargetValue(for: value, layout: layout)
        let allowsOvershoot = !isOutOfBounds(in: layout)
        let cancelAnimation = wasScrubbing
            ? settleAnimation(allowsOvershoot: allowsOvershoot)
            : resolvedAnimation
        withAnimation(cancelAnimation) {
            sliderState.finalizeDrag()
            value = targetValue
        }
        onEditingChanged(false)
    }

    /// Moves the slider to the tapped track coordinate when tap-to-seek is
    /// active.
    private func onTrackTapped(_ location: CGPoint, layout: ColorSliderLayout) {
        guard !sliderState.isDragging else { return }

        let rawValue = layout.normalizedValue(forTrackLocation: location)
        let targetValue = resolvedTargetValue(for: rawValue, layout: layout)

        onEditingChanged(true)
        withAnimation(settleAnimation()) {
            value = targetValue
        }
        onEditingChanged(false)
    }

    private func stepValue(by steps: Int) {
        let targetValue: Double
        if shouldSnapToColor, colorCount > 0 {
            let clamped = min(max(value, 0.0), 1.0)
            let currentIndex = min(max(0, Int(clamped * Double(colorCount))), colorCount - 1)
            let nextIndex = min(max(0, currentIndex + steps), colorCount - 1)
            targetValue = (Double(nextIndex) + 0.5) / Double(colorCount)
        } else {
            targetValue = min(max(value + (Double(steps) * accessibilityStep), 0.0), 1.0)
        }

        onEditingChanged(true)
        withAnimation(settleAnimation()) {
            value = targetValue
        }
        onEditingChanged(false)
    }

    private func jumpToBoundary(_ boundary: Double) {
        let targetValue: Double
        if shouldSnapToColor, colorCount > 0 {
            let index = boundary <= 0.0 ? 0 : (colorCount - 1)
            targetValue = (Double(index) + 0.5) / Double(colorCount)
        } else {
            targetValue = boundary
        }

        onEditingChanged(true)
        withAnimation(settleAnimation()) {
            value = targetValue
        }
        onEditingChanged(false)
    }

    private func handleKeyPress(_ press: KeyPress) -> KeyPress.Result {
        guard isEnabled else { return .ignored }
        let isRTL = layoutDirection == .rightToLeft

        switch press.key {
        case .leftArrow:
            stepValue(by: isRTL ? 1 : -1)
            return .handled
        case .rightArrow:
            stepValue(by: isRTL ? -1 : 1)
            return .handled
        case .downArrow:
            stepValue(by: -1)
            return .handled
        case .upArrow:
            stepValue(by: 1)
            return .handled
        case .home:
            jumpToBoundary(0.0)
            return .handled
        case .end:
            jumpToBoundary(1.0)
            return .handled
        default:
            return .ignored
        }
    }

    private func accessibilityAdjust(direction: AccessibilityAdjustmentDirection) {
        stepValue(by: direction == .increment ? 1 : -1)
    }

    nonisolated internal static func formattedAccessibilityValue(
        value: Double,
        colorName: String?,
        colorCount: Int,
        hidePercentage: Bool,
        formatter: (@Sendable (Double, String?) -> String)?
    ) -> String {
        if let formatter {
            return formatter(value, colorName)
        }

        let positionDescription: String
        if colorCount > 0 {
            let clamped = min(max(value, 0.0), 1.0)
            let index = min(max(0, Int(clamped * Double(colorCount))), colorCount - 1)
            let format = SpectrumAccessibilityStrings.localized(
                "hard_edge_slider_position_format",
                defaultValue: "%1$lld of %2$lld"
            )
            positionDescription = String(format: format, Int64(index + 1), Int64(colorCount))
        } else {
            positionDescription = value.formatted(.percent)
        }

        if let colorName {
            if hidePercentage { return colorName }

            let format = SpectrumAccessibilityStrings.localized(
                "continuous_slider_value_format",
                defaultValue: "%1$@, %2$@"
            )
            return String(format: format, colorName, positionDescription)
        }
        return hidePercentage ? "" : positionDescription
    }
}
