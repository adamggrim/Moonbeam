import SwiftUI

/// A structure that isolates layout mathematics and state normalization away
/// from the `ColorSlider` view.
internal struct ColorSliderLayout {
    var state: ColorSliderState
    let value: Double
    let axis: Axis
    let controlSize: ControlSize
    let dimensions: ColorSliderDimensions
    let previewPosition: Edge?
    let previewSpacing: CGFloat?

    var layoutDirection: LayoutDirection = .leftToRight
    var thumbStyle: ColorSliderThumbStyle = .standard
    var thumbVisibility: Visibility = .automatic
    var discreteColorCount: Int = 0
    var allowsRubberBanding: Bool = false

    private var isThumbHidden: Bool { thumbVisibility == .hidden }

    var resolvedLength: CGFloat { dimensions.sanitizedLength ?? 0 }
    var resolvedTrackThickness: CGFloat { dimensions.resolvedTrackThickness(for: controlSize) }
    var resolvedPreviewSize: CGFloat { dimensions.resolvedPreviewSize(for: controlSize) }

    internal struct DiscreteSegmentGeometry: Equatable, Sendable {
        let spacing: CGFloat
        let blockLength: CGFloat
    }

    /// Computes clamped inter-segment spacing and per-block main-axis length
    /// for a discrete track.
    internal static func discreteSegmentGeometry(
        trackLength: CGFloat,
        discreteColorCount: Int,
        segmentSpacing: CGFloat
    ) -> DiscreteSegmentGeometry {
        guard discreteColorCount > 0 else {
            return DiscreteSegmentGeometry(spacing: 0, blockLength: 0)
        }
        let safeLength = ColorSliderDimensions.sanitized(trackLength)
        let safeSpacing = ColorSliderDimensions.sanitized(segmentSpacing)
        let maximumSpacing: CGFloat = (discreteColorCount > 1 && safeLength > 0)
            ? (safeLength / CGFloat(discreteColorCount - 1))
            : 0
        let spacing = min(safeSpacing, maximumSpacing)
        let totalSpacing = spacing * CGFloat(discreteColorCount - 1)
        let blockLength = max(0, (safeLength - totalSpacing) / CGFloat(discreteColorCount))
        return DiscreteSegmentGeometry(spacing: spacing, blockLength: blockLength)
    }

    var discreteSegmentGeometry: DiscreteSegmentGeometry {
        Self.discreteSegmentGeometry(
            trackLength: resolvedLength,
            discreteColorCount: discreteColorCount,
            segmentSpacing: dimensions.sanitizedSegmentSpacing
        )
    }

    /// The effective spacing between adjacent discrete blocks, clamped so total
    /// gaps never exceed `resolvedLength`.
    var resolvedSegmentSpacing: CGFloat {
        discreteSegmentGeometry.spacing
    }

    /// The main-axis length of a single discrete color block after subtracting
    /// inter-segment spacing.
    var resolvedDiscreteBlockLength: CGFloat {
        discreteSegmentGeometry.blockLength
    }

    /// Center-to-center distance between adjacent discrete blocks (`block + gap`).
    private var segmentStride: CGFloat {
        resolvedDiscreteBlockLength + resolvedSegmentSpacing
    }

    /// The thumb thickness along the slider's main axis.
    ///
    /// For `.colorOutline`, matches one discrete color block plus both sides'
    /// outline padding and stroke width.
    var resolvedThumbThickness: CGFloat {
        switch thumbStyle {
        case .colorOutline(let lineWidth, let padding):
            let safeLineWidth = ColorSliderDimensions.sanitized(lineWidth)
            let safePadding = ColorSliderDimensions.sanitized(padding)
            let blockWidth = discreteColorCount > 0
                ? resolvedDiscreteBlockLength
                : (dimensions.sanitizedThumbThickness ?? resolvedTrackThickness)
            return blockWidth + (safePadding * 2) + safeLineWidth
        case .standard:
            return dimensions.sanitizedThumbThickness ?? resolvedTrackThickness
        }
    }

    /// The thumb length along the slider's cross axis.
    ///
    /// For `.colorOutline`, matches the track thickness plus both sides'
    /// outline padding and stroke width.
    var resolvedThumbLength: CGFloat {
        dimensions.resolvedThumbLength(for: controlSize, thumbStyle: thumbStyle)
    }

    /// The outer cross-axis extent of the slider, accounting for both track
    /// thickness and thumb geometry.
    var resolvedCrossAxisLength: CGFloat {
        dimensions.resolvedCrossAxisLength(
            for: controlSize,
            thumbStyle: thumbStyle,
            thumbVisibility: thumbVisibility
        )
    }

    /// The signed cross-axis offset from the track center to the floating color
    /// preview.
    ///
    /// Negative values place the preview on the `.top`/`.leading` (default)
    /// side; positive values place it on the `.bottom`/`.trailing` side.
    var resolvedPreviewOffset: CGFloat {
        let spacing = abs(previewSpacing ?? ColorSliderDefaults.previewSpacing(for: controlSize))
        let spacingOffset = (resolvedCrossAxisLength / 2) + (resolvedPreviewSize / 2) + spacing
        switch previewPosition {
        case .bottom, .trailing:
            return spacingOffset
        case .top, .leading, nil:
            return -spacingOffset
        }
    }

    var halfThumbThickness: CGFloat { resolvedThumbThickness / 2 }

    /// Inset to adjust the leading and trailing bounds of the draggable thumb
    /// on the main axis.
    var mainAxisThumbInset: CGFloat {
        switch thumbStyle {
        case .colorOutline(let lineWidth, let padding):
            let safeLineWidth = ColorSliderDimensions.sanitized(lineWidth)
            let safePadding = ColorSliderDimensions.sanitized(padding)
            return -(safePadding + (safeLineWidth / 2))
        case .standard:
            return (resolvedTrackThickness - resolvedThumbThickness) / 2
        }
    }

    /// Applies asymptotic resistance to drag distance beyond an outer track
    /// boundary.
    ///
    /// - Parameters:
    ///   - overflow: The positive drag distance in points past the outer
    ///     boundary.
    ///   - limit: The asymptotic maximum displacement in points.
    ///   - resistance: The drag resistance coefficient.
    /// - Returns: The damped displacement in points.
    internal static func rubberBandOffset(
        _ overflow: CGFloat,
        limit: CGFloat,
        resistance: CGFloat
    ) -> CGFloat {
        guard overflow > 0, limit > 0, resistance > 0 else { return 0 }
        return (overflow * limit * resistance) / (limit + resistance * overflow)
    }

    /// Computes outer boundary clamping, edge alignment and volume-conserving
    /// squash geometry for a main-axis thumb offset.
    internal static func thumbOuterBoundaryState(
        mainAxisOffset: CGFloat,
        bounds: ClosedRange<CGFloat>?,
        thumbSize: CGSize,
        axis: Axis,
        maximumSquash: CGFloat
    ) -> ColorSliderStyleConfiguration.ThumbBoundaryState {
        let restingMain = axis == .horizontal ? thumbSize.width : thumbSize.height
        let restingCross = axis == .horizontal ? thumbSize.height : thumbSize.width

        guard let bounds, maximumSquash > 0, restingMain > 0, restingCross > 0 else {
            return ColorSliderStyleConfiguration.ThumbBoundaryState(
                clampedOffset: mainAxisOffset,
                squashedSize: thumbSize,
                alignment: .center
            )
        }

        let clampedOffset: CGFloat
        let overflow: CGFloat
        let alignment: Alignment

        if mainAxisOffset < bounds.lowerBound {
            clampedOffset = bounds.lowerBound
            overflow = bounds.lowerBound - mainAxisOffset
            alignment = axis == .horizontal ? .leading : .bottom
        } else if mainAxisOffset > bounds.upperBound {
            clampedOffset = bounds.upperBound
            overflow = mainAxisOffset - bounds.upperBound
            alignment = axis == .horizontal ? .trailing : .top
        } else {
            return ColorSliderStyleConfiguration.ThumbBoundaryState(
                clampedOffset: mainAxisOffset,
                squashedSize: thumbSize,
                alignment: .center
            )
        }

        let maxDelta = restingMain * maximumSquash
        let delta = rubberBandOffset(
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

        return ColorSliderStyleConfiguration.ThumbBoundaryState(
            clampedOffset: clampedOffset,
            squashedSize: squashedSize,
            alignment: alignment
        )
    }

    /// The thumb leading-edge position when the track is unmeasured
    /// (`resolvedLength == 0`) or shorter than the thumb.
    private var collapsedThumbPosition: CGFloat {
        resolvedLength > 0
            ? (resolvedLength - resolvedThumbThickness) / 2
            : mainAxisThumbInset
    }

    /// Clamps a value to `0.0...1.0`, mapping `NaN` to `0.0`.
    internal static func clampedValue(_ value: Double) -> Double {
        guard !value.isNaN else { return 0.0 }
        return min(max(value, 0.0), 1.0)
    }

    /// Maps a normalized slider value (`0...1`) to a point along the track.
    private func trackPosition(for normalizedValue: Double) -> CGFloat {
        let clamped = Self.clampedValue(normalizedValue)
        guard discreteColorCount > 1, resolvedSegmentSpacing > 0 else {
            return CGFloat(clamped) * resolvedLength
        }
        let blockIndex = (CGFloat(clamped) * CGFloat(discreteColorCount)) - 0.5
        return (resolvedDiscreteBlockLength / 2) + (blockIndex * segmentStride)
    }

    /// Inverse of `trackPosition(for:)`: converts a track coordinate back into
    /// a clamped `0...1` slider value.
    private func normalizedValue(forTrackPosition position: CGFloat) -> Double {
        guard resolvedLength > 0 else { return Self.clampedValue(value) }
        guard discreteColorCount > 1, resolvedSegmentSpacing > 0, segmentStride > 0 else {
            return Self.clampedValue(Double(position / resolvedLength))
        }
        let blockIndex = (position - (resolvedDiscreteBlockLength / 2)) / segmentStride
        return Self.clampedValue(Double((blockIndex + 0.5) / CGFloat(discreteColorCount)))
    }

    /// Calculates the resting leading-edge thumb position for a normalized
    /// slider value.
    func thumbPosition(for normalizedValue: Double) -> CGFloat {
        guard let bounds = thumbMainAxisBounds else {
            return collapsedThumbPosition
        }
        let pos = trackPosition(for: normalizedValue)
        return min(
            max(pos - halfThumbThickness, bounds.lowerBound),
            bounds.upperBound
        )
    }

    /// The unclamped starting main-axis position of the thumb's leading edge
    /// before applying the active drag translation.
    private var unclampedDragBasePosition: CGFloat {
        let baseValue = Self.clampedValue(state.isDragging ? (state.dragStartValue ?? value) : value)
        return trackPosition(for: baseValue) - halfThumbThickness
    }

    /// The unclamped main-axis position of the thumb's leading edge during an
    /// active drag, or its resting position when idle.
    var liveContainerThumbDrag: CGFloat {
        state.isDragging
            ? unclampedDragBasePosition + state.liveContainerDrag
            : unclampedDragBasePosition
    }

    /// The clamped main-axis position of the current selected color on the
    /// slider.
    ///
    /// For most of the slider, corresponds with the main-axis position of the
    /// draggable thumb's center. At the start or end of the slider, can extend
    /// beyond the thumb's center to the start or end of the thumb.
    var liveColorPosition: CGFloat {
        min(max(liveContainerThumbDrag + halfThumbThickness, 0), resolvedLength)
    }

    /// The normalized position of the current selected color in `0.0...1.0`,
    /// falling back to the clamped `value`.
    var liveNormalizedColorPosition: Double {
        guard resolvedLength > 0 else {
            return Self.clampedValue(value)
        }
        return normalizedValue(forTrackPosition: liveContainerThumbDrag + halfThumbThickness)
    }

    /// The asymptotic maximum displacement in points past an outer boundary,
    /// scaled to the thumb's resolved main-axis size.
    var resolvedRubberBandLimit: CGFloat {
        resolvedThumbThickness * ColorSliderDefaults.rubberBandLimitMultiplier
    }

    /// The clamped or rubber-banded main-axis position of the leading edge of
    /// the draggable thumb.
    var liveThumbPosition: CGFloat {
        guard let bounds = thumbMainAxisBounds else {
            return collapsedThumbPosition
        }

        let minPosition = bounds.lowerBound
        let maxPosition = bounds.upperBound

        guard allowsRubberBanding, state.isDragging else {
            return min(max(liveContainerThumbDrag, minPosition), maxPosition)
        }

        let limit = resolvedRubberBandLimit
        let effectiveMin = min(unclampedDragBasePosition, minPosition)
        let effectiveMax = max(unclampedDragBasePosition, maxPosition)

        if liveContainerThumbDrag < effectiveMin {
            let overflow = effectiveMin - liveContainerThumbDrag
            return minPosition - Self.rubberBandOffset(
                overflow,
                limit: limit,
                resistance: ColorSliderDefaults.rubberBandResistance
            )
        } else if liveContainerThumbDrag > effectiveMax {
            let overflow = liveContainerThumbDrag - effectiveMax
            return maxPosition + Self.rubberBandOffset(
                overflow,
                limit: limit,
                resistance: ColorSliderDefaults.rubberBandResistance
            )
        }

        return min(max(liveContainerThumbDrag, minPosition), maxPosition)
    }

    /// The main-axis point where the floating color preview centers.
    private var previewAnchorMainAxisPosition: CGFloat {
        isThumbHidden ? liveColorPosition : (liveThumbPosition + halfThumbThickness)
    }

    /// The main axis offset for the floating color preview.
    var previewMainAxisOffset: CGFloat {
        let maxOffset = resolvedLength - resolvedPreviewSize
        guard maxOffset >= 0 else {
            return maxOffset / 2
        }

        let centeredOffset = previewAnchorMainAxisPosition - (resolvedPreviewSize / 2)
        return min(max(centeredOffset, 0), maxOffset)
    }

    /// The scale anchor in the preview's coordinate space closest to and
    /// aligned with the draggable thumb or active color point.
    var previewScaleAnchor: UnitPoint {
        let relativeMainAxis: CGFloat = resolvedPreviewSize > 0
            ? min(max((previewAnchorMainAxisPosition - previewMainAxisOffset) / resolvedPreviewSize, 0.0), 1.0)
            : 0.5

        let isRightToLeft = layoutDirection == .rightToLeft

        if axis == .horizontal {
            let anchorX = isRightToLeft ? (1.0 - relativeMainAxis) : relativeMainAxis
            let crossAxisLimit = resolvedPreviewOffset > 0 ? 0.0 : 1.0
            return UnitPoint(x: anchorX, y: crossAxisLimit)
        } else {
            let crossOffset = isRightToLeft ? -resolvedPreviewOffset : resolvedPreviewOffset
            let crossAxisLimit = crossOffset > 0 ? 0.0 : 1.0
            return UnitPoint(x: crossAxisLimit, y: 1.0 - relativeMainAxis)
        }
    }

    /// The offset of the thumb's leading edge.
    var thumbOffset: CGFloat {
        liveThumbPosition
    }

    /// The resting main-axis range of the thumb's leading edge, or `nil` when
    /// the track is unmeasured or shorter than the thumb.
    var thumbMainAxisBounds: ClosedRange<CGFloat>? {
        guard resolvedLength > 0 else { return nil }
        let minPosition = mainAxisThumbInset
        let maxPosition = resolvedLength - resolvedThumbThickness - mainAxisThumbInset
        return maxPosition >= minPosition ? minPosition...maxPosition : nil
    }

    /// The resolved size of the slider track matching `TrackView`.
    var trackSize: CGSize {
        CGSize(
            width: axis == .horizontal ? resolvedLength : resolvedTrackThickness,
            height: axis == .horizontal ? resolvedTrackThickness : resolvedLength
        )
    }

    /// The resting size of the thumb matching `ThumbView`.
    var thumbSize: CGSize {
        CGSize(
            width: axis == .horizontal ? resolvedThumbThickness : resolvedThumbLength,
            height: axis == .horizontal ? resolvedThumbLength : resolvedThumbThickness
        )
    }

    /// The outer boundary clamping and squash state for the thumb's current
    /// offset.
    var thumbOuterBoundaryState: ColorSliderStyleConfiguration.ThumbBoundaryState {
        Self.thumbOuterBoundaryState(
            mainAxisOffset: thumbOffset,
            bounds: thumbMainAxisBounds,
            thumbSize: thumbSize,
            axis: axis,
            maximumSquash: allowsRubberBanding ? ColorSliderDefaults.maximumSquashFraction : 0
        )
    }

    /// The spatial offset for the draggable thumb.
    var thumbOffsetSize: CGSize {
        let isRightToLeft = layoutDirection == .rightToLeft
        let xOffset = axis == .horizontal ? (isRightToLeft ? -thumbOffset : thumbOffset) : 0

        return CGSize(
            width: xOffset,
            height: axis == .horizontal ? 0 : -thumbOffset
        )
    }

    /// The spatial offset for the floating color preview.
    var previewOffsetSize: CGSize {
        let isRightToLeft = layoutDirection == .rightToLeft

        let horizontalMain = isRightToLeft ? -previewMainAxisOffset : previewMainAxisOffset
        let verticalCross = isRightToLeft ? -resolvedPreviewOffset : resolvedPreviewOffset

        return CGSize(
            width: axis == .horizontal ? horizontalMain : verticalCross,
            height: axis == .horizontal ? resolvedPreviewOffset : -previewMainAxisOffset
        )
    }

    /// Calculates the normalized slider value (0.0 to 1.0) for a given drag state.
    func normalizedValue(for updatedState: ColorSliderState) -> Double {
        var updatedLayout = self
        updatedLayout.state = updatedState
        return updatedLayout.liveNormalizedColorPosition
    }

    /// Calculates the normalized slider value (0.0 to 1.0) for a tap location
    /// on the track.
    func normalizedValue(forTrackLocation location: CGPoint) -> Double {
        guard resolvedLength > 0 else { return Self.clampedValue(value) }

        let rawPosition: CGFloat
        if axis == .horizontal {
            rawPosition = layoutDirection == .rightToLeft
                ? (resolvedLength - location.x)
                : location.x
        } else {
            rawPosition = resolvedLength - location.y
        }

        return normalizedValue(forTrackPosition: rawPosition)
    }

    /// Clamps `rawValue` to `0.0...1.0` and optionally aligns it to the center
    /// of the corresponding discrete color block.
    func snappedValue(for rawValue: Double, snapsToColor: Bool) -> Double {
        let clamped = Self.clampedValue(rawValue)
        guard snapsToColor, discreteColorCount > 0 else { return clamped }
        let index = min(max(0, Int(clamped * Double(discreteColorCount))), discreteColorCount - 1)
        return (Double(index) + 0.5) / Double(discreteColorCount)
    }
}
