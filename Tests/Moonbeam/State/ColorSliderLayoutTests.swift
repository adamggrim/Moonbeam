import Testing
@testable import Moonbeam
import SwiftUI

@Suite struct ColorSliderLayoutTests {
    @Test("Preview centers over the thumb in the middle of the track")
    func previewCentered() {
        let state = ColorSliderState()
        let layout = ColorSliderLayout(
            state: state,
            value: 0.5,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: ColorSliderDimensions(length: 100.0, thickness: 10.0, previewSize: 30.0),
            previewPosition: nil,
            previewSpacing: nil
        )

        #expect(layout.previewMainAxisOffset == 35.0)
        #expect(layout.previewScaleAnchor.x == 0.5)
    }

    @Test("Preview clamps at the minimum edge of the track")
    func previewClampsToMinEdge() {
        var state = ColorSliderState()
        state.updateDrag(translation: -500.0, currentValue: 0.1)

        let layout = ColorSliderLayout(
            state: state,
            value: 0.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: ColorSliderDimensions(length: 100.0, thickness: 10.0, previewSize: 30.0),
            previewPosition: nil,
            previewSpacing: nil
        )

        #expect(layout.previewMainAxisOffset == 0.0)
        #expect(abs(layout.previewScaleAnchor.x - 0.166) < 0.01)
    }

    @Test("Preview clamps at the maximum edge of the track")
    func previewClampsToMaxEdge() {
        var state = ColorSliderState()
        state.updateDrag(translation: 500.0, currentValue: 0.9)

        let layout = ColorSliderLayout(
            state: state,
            value: 1.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: ColorSliderDimensions(length: 100.0, thickness: 10.0, previewSize: 30.0),
            previewPosition: nil,
            previewSpacing: nil
        )

        #expect(layout.previewMainAxisOffset == 70.0)
        #expect(abs(layout.previewScaleAnchor.x - 0.833) < 0.01)
    }

    @Test("Press at 0.0 and 1.0 does not jump the normalized value")
    func zeroTranslationPressAtEndpoints() {
        for endpoint in [0.0, 1.0] {
            var state = ColorSliderState()
            state.updateDrag(translation: 0.0, currentValue: endpoint)

            let layout = ColorSliderLayout(
                state: state,
                value: endpoint,
                axis: .horizontal,
                controlSize: .regular,
                dimensions: ColorSliderDimensions(length: 200.0, thickness: 24.0),
                previewPosition: nil,
                previewSpacing: nil
            )

            #expect(layout.normalizedValue(for: state) == endpoint)
        }
    }

    @Test("Color outline thumb frames discrete blocks with symmetric padding and stroke width")
    func colorOutlineGeometryAndOffsets() {
        let thumbStyle = ColorSliderThumbStyle.colorOutline(lineWidth: 2.0, padding: 4.0)
        let dimensions = ColorSliderDimensions(length: 240.0, thickness: 20.0)

        let firstBlockLayout = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.5 / 6.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: nil,
            previewSpacing: nil,
            thumbStyle: thumbStyle,
            colorBlockCount: 6
        )

        #expect(firstBlockLayout.resolvedThumbThickness == 50.0)
        #expect(firstBlockLayout.resolvedThumbLength == 30.0)
        #expect(firstBlockLayout.mainAxisThumbInset == -5.0)
        #expect(firstBlockLayout.thumbOffsetSize == CGSize(width: -5.0, height: 0.0))

        let lastBlockLayout = ColorSliderLayout(
            state: ColorSliderState(),
            value: 5.5 / 6.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: nil,
            previewSpacing: nil,
            thumbStyle: thumbStyle,
            colorBlockCount: 6
        )

        #expect(lastBlockLayout.thumbOffsetSize == CGSize(width: 195.0, height: 0.0))

        let spacedDimensions = ColorSliderDimensions(length: 204.0, thickness: 20.0, colorBlockSpacing: 4.0)
        let spacedLayout = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.125,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: spacedDimensions,
            previewPosition: nil,
            previewSpacing: nil,
            thumbStyle: thumbStyle,
            colorBlockCount: 4
        )
        #expect(spacedLayout.resolvedColorBlockSpacing == 4.0)
        #expect(spacedLayout.resolvedColorBlockLength == 48.0)

        let overSpaced = ColorSliderLayout.colorBlockGeometry(
            trackLength: 60.0,
            colorBlockCount: 4,
            colorBlockSpacing: 50.0
        )
        #expect(overSpaced.spacing == 20.0)
        #expect(overSpaced.length == 0.0)
    }

    @Test("Tap-to-seek clamps track locations across orientations and directions")
    func tapToSeekNormalizedValues() {
        let dimensions = ColorSliderDimensions(length: 200.0, thickness: 20.0)

        let ltrHorizontal = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: nil,
            previewSpacing: nil,
            layoutDirection: .leftToRight
        )
        #expect(ltrHorizontal.normalizedValue(forTrackLocation: CGPoint(x: 50.0, y: 10.0)) == 0.25)
        #expect(ltrHorizontal.normalizedValue(forTrackLocation: CGPoint(x: -10.0, y: 10.0)) == 0.0)
        #expect(ltrHorizontal.normalizedValue(forTrackLocation: CGPoint(x: 250.0, y: 10.0)) == 1.0)

        let rtlHorizontal = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: nil,
            previewSpacing: nil,
            layoutDirection: .rightToLeft
        )
        #expect(rtlHorizontal.normalizedValue(forTrackLocation: CGPoint(x: 50.0, y: 10.0)) == 0.75)

        let vertical = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.0,
            axis: .vertical,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: nil,
            previewSpacing: nil
        )
        #expect(vertical.normalizedValue(forTrackLocation: CGPoint(x: 10.0, y: 50.0)) == 0.75)
        #expect(vertical.normalizedValue(forTrackLocation: CGPoint(x: 10.0, y: 200.0)) == 0.0)
        #expect(vertical.normalizedValue(forTrackLocation: CGPoint(x: 10.0, y: 0.0)) == 1.0)
    }

    @Test("Snapping aligns values to discrete block centers when enabled")
    func snapsToDiscreteColorCenters() {
        let layout = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: ColorSliderDimensions(length: 200.0),
            previewPosition: nil,
            previewSpacing: nil,
            colorBlockCount: 4
        )

        #expect(layout.snappedValue(for: 0.0, snapsToColor: true) == 0.125)
        #expect(layout.snappedValue(for: 0.24, snapsToColor: true) == 0.125)
        #expect(layout.snappedValue(for: 0.26, snapsToColor: true) == 0.375)
        #expect(layout.snappedValue(for: 1.0, snapsToColor: true) == 0.875)
        #expect(layout.snappedValue(for: 0.24, snapsToColor: false) == 0.24)
        #expect(layout.snappedValue(for: 1.5, snapsToColor: false) == 1.0)
    }

    @Test("RTL layout mirrors horizontal offsets, vertical preview cross-axis and scale anchors")
    func rtlOffsetsAndScaleAnchors() {
        let dimensions = ColorSliderDimensions(
            length: 100.0,
            thickness: 10.0,
            previewSize: 30.0
        )

        let horizontalMid = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.2,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: .top,
            previewSpacing: 30.0,
            layoutDirection: .rightToLeft
        )
        #expect(horizontalMid.thumbOffsetSize == CGSize(width: -15.0, height: 0.0))
        #expect(horizontalMid.previewOffsetSize == CGSize(width: -5.0, height: -55.0))

        let horizontalMin = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: .top,
            previewSpacing: 30.0,
            layoutDirection: .rightToLeft
        )
        #expect(abs(horizontalMin.previewScaleAnchor.x - (5.0 / 6.0)) < 0.001)
        #expect(horizontalMin.previewScaleAnchor.y == 1.0)

        let verticalLeading = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.2,
            axis: .vertical,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: .leading,
            previewSpacing: 30.0,
            layoutDirection: .rightToLeft
        )
        #expect(verticalLeading.thumbOffsetSize == CGSize(width: 0.0, height: -15.0))
        #expect(verticalLeading.previewOffsetSize == CGSize(width: 55.0, height: -5.0))
        #expect(verticalLeading.previewScaleAnchor == UnitPoint(x: 0.0, y: 0.5))

        let verticalTrailing = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.2,
            axis: .vertical,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: .trailing,
            previewSpacing: 30.0,
            layoutDirection: .rightToLeft
        )
        #expect(verticalTrailing.previewOffsetSize == CGSize(width: -55.0, height: -5.0))
        #expect(verticalTrailing.previewScaleAnchor == UnitPoint(x: 1.0, y: 0.5))
    }

    @Test("Rubber banding offset returns zero for non-positive inputs and approaches limits asymptotically")
    func rubberBandOffsetBounds() {
        #expect(ColorSliderLayout.rubberBandOffset(0.0, limit: 24.0, resistance: 0.55) == 0.0)
        #expect(ColorSliderLayout.rubberBandOffset(-10.0, limit: 24.0, resistance: 0.55) == 0.0)
        #expect(ColorSliderLayout.rubberBandOffset(20.0, limit: 0.0, resistance: 0.55) == 0.0)
        #expect(ColorSliderLayout.rubberBandOffset(20.0, limit: 24.0, resistance: 0.0) == 0.0)

        let smallPull = ColorSliderLayout.rubberBandOffset(10.0, limit: 24.0, resistance: 0.55)
        let mediumPull = ColorSliderLayout.rubberBandOffset(50.0, limit: 24.0, resistance: 0.55)
        let extremePull = ColorSliderLayout.rubberBandOffset(10_000.0, limit: 24.0, resistance: 0.55)

        #expect(abs(smallPull - ((10.0 * 24.0 * 0.55) / (24.0 + 0.55 * 10.0))) < 0.0001)
        #expect(smallPull < mediumPull)
        #expect(mediumPull < extremePull)
        #expect(extremePull < 24.0)
        #expect(extremePull > 23.0)
    }

    @Test("Rubber banding displaces thumb past track edges while clamping color position")
    func liveThumbPositionRubberBanding() {
        let dimensions = ColorSliderDimensions(length: 100.0, thickness: 10.0)

        var leadingState = ColorSliderState()
        leadingState.updateDrag(translation: -40.0, currentValue: 0.0)

        let clampedLeading = ColorSliderLayout(
            state: leadingState,
            value: 0.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: nil,
            previewSpacing: nil,
            allowsRubberBanding: false
        )
        #expect(clampedLeading.liveThumbPosition == 0.0)
        #expect(clampedLeading.liveColorPosition == 0.0)

        let rubberBandedLeading = ColorSliderLayout(
            state: leadingState,
            value: 0.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: nil,
            previewSpacing: nil,
            allowsRubberBanding: true
        )
        let expectedOffset = ColorSliderLayout.rubberBandOffset(
            40.0,
            limit: rubberBandedLeading.resolvedRubberBandLimit,
            resistance: ColorSliderDefaults.rubberBandResistance
        )
        #expect(abs(rubberBandedLeading.liveThumbPosition - (-expectedOffset)) < 0.0001)

        var stationaryDragState = ColorSliderState()
        stationaryDragState.updateDrag(translation: 0.0, currentValue: 0.0)
        let stationaryDragLayout = ColorSliderLayout(
            state: stationaryDragState,
            value: 0.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: nil,
            previewSpacing: nil,
            allowsRubberBanding: true
        )
        #expect(stationaryDragLayout.liveThumbPosition == 0.0)

        var inwardDragState = ColorSliderState()
        inwardDragState.updateDrag(translation: 2.0, currentValue: 0.0)
        let inwardDragLayout = ColorSliderLayout(
            state: inwardDragState,
            value: 0.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: nil,
            previewSpacing: nil,
            allowsRubberBanding: true
        )
        #expect(inwardDragLayout.liveThumbPosition == 0.0)

        let miniLimit = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.0,
            axis: .horizontal,
            controlSize: .mini,
            dimensions: ColorSliderDimensions(length: 100.0),
            previewPosition: nil,
            previewSpacing: nil
        ).resolvedRubberBandLimit
        let regularLimit = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: ColorSliderDimensions(length: 100.0),
            previewPosition: nil,
            previewSpacing: nil
        ).resolvedRubberBandLimit
        let extraLargeLimit = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.0,
            axis: .horizontal,
            controlSize: .extraLarge,
            dimensions: ColorSliderDimensions(length: 100.0),
            previewPosition: nil,
            previewSpacing: nil
        ).resolvedRubberBandLimit

        #expect(miniLimit < regularLimit)
        #expect(regularLimit < extraLargeLimit)
        #expect(rubberBandedLeading.resolvedRubberBandLimit < regularLimit)
        #expect(rubberBandedLeading.liveColorPosition == 0.0)

        var trailingState = ColorSliderState()
        trailingState.updateDrag(translation: 40.0, currentValue: 1.0)

        let rubberBandedTrailing = ColorSliderLayout(
            state: trailingState,
            value: 1.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: nil,
            previewSpacing: nil,
            allowsRubberBanding: true
        )
        #expect(abs(rubberBandedTrailing.liveThumbPosition - (90.0 + expectedOffset)) < 0.0001)
        #expect(rubberBandedTrailing.liveColorPosition == 100.0)

        trailingState.finalizeDrag()
        let idleTrailing = ColorSliderLayout(
            state: trailingState,
            value: 1.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: nil,
            previewSpacing: nil,
            allowsRubberBanding: true
        )
        #expect(idleTrailing.liveThumbPosition == 90.0)
    }

    @Test("Preview offset calculates distance and direction from spacing and position")
    func previewSpacingResolution() {
        let miniDefault = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.5,
            axis: .horizontal,
            controlSize: .mini,
            dimensions: ColorSliderDimensions(length: 100.0),
            previewPosition: nil,
            previewSpacing: nil
        )
        let expectedMiniOffset = -(
            ColorSliderDefaults.trackThickness(for: .mini)
                + (ColorSliderDefaults.previewSize(for: .mini) / 2.0)
                + ColorSliderDefaults.previewSpacing(for: .mini)
        )
        #expect(miniDefault.resolvedPreviewOffset == expectedMiniOffset)

        let customBottom = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.5,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: ColorSliderDimensions(length: 100.0, thickness: 20.0, previewSize: 60.0),
            previewPosition: .bottom,
            previewSpacing: 12.0
        )
        #expect(customBottom.resolvedPreviewOffset == 62.0)

        let customTrailing = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.5,
            axis: .vertical,
            controlSize: .regular,
            dimensions: ColorSliderDimensions(length: 100.0, thickness: 20.0, previewSize: 60.0),
            previewPosition: .trailing,
            previewSpacing: 12.0
        )
        #expect(customTrailing.resolvedPreviewOffset == 62.0)

        let negativeSpacingNormalized = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.5,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: ColorSliderDimensions(length: 100.0, thickness: 20.0, previewSize: 60.0),
            previewPosition: .top,
            previewSpacing: -12.0
        )
        #expect(negativeSpacingNormalized.resolvedPreviewOffset == -62.0)

        let colorOutlineTop = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.5,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: ColorSliderDimensions(length: 100.0, thickness: 20.0, previewSize: 60.0),
            previewPosition: .top,
            previewSpacing: 12.0,
            thumbStyle: .colorOutline(lineWidth: 2.0, padding: 4.0),
            colorBlockCount: 4
        )
        #expect(colorOutlineTop.resolvedPreviewOffset == -58.0)
    }

    @Test("Cross-axis Edge values map top/leading to default side and bottom/trailing to opposite side")
    func crossAxisEdgeFallbacks() {
        let dimensions = ColorSliderDimensions(length: 100.0, thickness: 20.0, previewSize: 60.0)

        let horizontalLeading = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.5,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: .leading,
            previewSpacing: 12.0
        )
        #expect(horizontalLeading.resolvedPreviewOffset == -62.0)

        let horizontalTrailing = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.5,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: .trailing,
            previewSpacing: 12.0
        )
        #expect(horizontalTrailing.resolvedPreviewOffset == 62.0)

        let verticalTop = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.5,
            axis: .vertical,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: .top,
            previewSpacing: 12.0
        )
        #expect(verticalTop.resolvedPreviewOffset == -62.0)

        let verticalBottom = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.5,
            axis: .vertical,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: .bottom,
            previewSpacing: 12.0
        )
        #expect(verticalBottom.resolvedPreviewOffset == 62.0)
    }

    @Test("Thumb outer boundary state passes through unmodified when in bounds or squash is disabled")
    func thumbOuterBoundaryStateInBoundsAndDisabled() {
        let restingSize = CGSize(width: 50.0, height: 30.0)
        let bounds: ClosedRange<CGFloat> = -5.0...195.0

        let inBounds = ColorSliderLayout.thumbOuterBoundaryState(
            mainAxisOffset: 80.0,
            bounds: bounds,
            thumbSize: restingSize,
            axis: .horizontal,
            maximumSquash: 0.16
        )
        #expect(inBounds.clampedOffset == 80.0)
        #expect(inBounds.squashedSize == restingSize)
        #expect(inBounds.alignment == .center)

        let disabled = ColorSliderLayout.thumbOuterBoundaryState(
            mainAxisOffset: -20.0,
            bounds: bounds,
            thumbSize: restingSize,
            axis: .horizontal,
            maximumSquash: 0.0
        )
        #expect(disabled.clampedOffset == -20.0)
        #expect(disabled.squashedSize == restingSize)
        #expect(disabled.alignment == .center)

        let missingBounds = ColorSliderLayout.thumbOuterBoundaryState(
            mainAxisOffset: -20.0,
            bounds: nil,
            thumbSize: restingSize,
            axis: .horizontal,
            maximumSquash: 0.16
        )
        #expect(missingBounds.clampedOffset == -20.0)
        #expect(missingBounds.squashedSize == restingSize)
        #expect(missingBounds.alignment == .center)
    }

    @Test("Thumb outer boundary state clamps to bounds, aligns to the outer boundary and conserves area")
    func thumbOuterBoundaryStateClampingAlignmentAndAreaConservation() {
        let horizontalSize = CGSize(width: 50.0, height: 30.0)
        let horizontalArea = horizontalSize.width * horizontalSize.height
        let bounds: ClosedRange<CGFloat> = -5.0...195.0

        let leadingHit = ColorSliderLayout.thumbOuterBoundaryState(
            mainAxisOffset: -15.0,
            bounds: bounds,
            thumbSize: horizontalSize,
            axis: .horizontal,
            maximumSquash: 0.16
        )
        #expect(leadingHit.clampedOffset == -5.0)
        #expect(leadingHit.alignment == .leading)
        #expect(leadingHit.squashedSize.width < horizontalSize.width)
        #expect(leadingHit.squashedSize.height > horizontalSize.height)
        #expect(abs((leadingHit.squashedSize.width * leadingHit.squashedSize.height) - horizontalArea) < 0.001)

        let trailingHit = ColorSliderLayout.thumbOuterBoundaryState(
            mainAxisOffset: 205.0,
            bounds: bounds,
            thumbSize: horizontalSize,
            axis: .horizontal,
            maximumSquash: 0.16
        )
        #expect(trailingHit.clampedOffset == 195.0)
        #expect(trailingHit.alignment == .trailing)
        #expect(abs(trailingHit.squashedSize.width - leadingHit.squashedSize.width) < 0.0001)
        #expect(abs(trailingHit.squashedSize.height - leadingHit.squashedSize.height) < 0.0001)

        let verticalSize = CGSize(width: 30.0, height: 50.0)
        let verticalArea = verticalSize.width * verticalSize.height

        let bottomHit = ColorSliderLayout.thumbOuterBoundaryState(
            mainAxisOffset: -15.0,
            bounds: bounds,
            thumbSize: verticalSize,
            axis: .vertical,
            maximumSquash: 0.16
        )
        #expect(bottomHit.clampedOffset == -5.0)
        #expect(bottomHit.alignment == .bottom)
        #expect(bottomHit.squashedSize.height < verticalSize.height)
        #expect(bottomHit.squashedSize.width > verticalSize.width)
        #expect(abs((bottomHit.squashedSize.width * bottomHit.squashedSize.height) - verticalArea) < 0.001)

        let topHit = ColorSliderLayout.thumbOuterBoundaryState(
            mainAxisOffset: 205.0,
            bounds: bounds,
            thumbSize: verticalSize,
            axis: .vertical,
            maximumSquash: 0.16
        )
        #expect(topHit.clampedOffset == 195.0)
        #expect(topHit.alignment == .top)
        #expect(abs(topHit.squashedSize.width - bottomHit.squashedSize.width) < 0.0001)
        #expect(abs(topHit.squashedSize.height - bottomHit.squashedSize.height) < 0.0001)
    }

    @Test("Thumb outer boundary squash increases monotonically and approaches maximumSquash asymptotically")
    func thumbOuterBoundarySquashAsymptoticBounds() {
        let restingSize = CGSize(width: 50.0, height: 30.0)
        let restingArea = restingSize.width * restingSize.height
        let bounds: ClosedRange<CGFloat> = 0.0...200.0
        let maximumSquash: CGFloat = 0.16
        let minMainAxis = restingSize.width * (1.0 - maximumSquash)

        let lightHit = ColorSliderLayout.thumbOuterBoundaryState(
            mainAxisOffset: -4.0,
            bounds: bounds,
            thumbSize: restingSize,
            axis: .horizontal,
            maximumSquash: maximumSquash
        )
        let heavyHit = ColorSliderLayout.thumbOuterBoundaryState(
            mainAxisOffset: -40.0,
            bounds: bounds,
            thumbSize: restingSize,
            axis: .horizontal,
            maximumSquash: maximumSquash
        )
        let extremeHit = ColorSliderLayout.thumbOuterBoundaryState(
            mainAxisOffset: -10_000.0,
            bounds: bounds,
            thumbSize: restingSize,
            axis: .horizontal,
            maximumSquash: maximumSquash
        )

        #expect(lightHit.squashedSize.width > heavyHit.squashedSize.width)
        #expect(heavyHit.squashedSize.width > extremeHit.squashedSize.width)
        #expect(extremeHit.squashedSize.width > minMainAxis)
        #expect(extremeHit.squashedSize.width < minMainAxis + 0.1)
        #expect(abs((extremeHit.squashedSize.width * extremeHit.squashedSize.height) - restingArea) < 0.001)
    }

    @Test("Layout thumbOuterBoundaryState reflects live rubber-banding drag past outer boundaries")
    func layoutLiveThumbOuterBoundaryState() {
        var state = ColorSliderState()
        state.updateDrag(translation: -40.0, currentValue: 0.0)

        let layout = ColorSliderLayout(
            state: state,
            value: 0.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: ColorSliderDimensions(length: 240.0, thickness: 20.0),
            previewPosition: nil,
            previewSpacing: nil,
            thumbStyle: .colorOutline(lineWidth: 2.0, padding: 4.0),
            colorBlockCount: 6,
            allowsRubberBanding: true
        )

        let boundaryState = layout.thumbOuterBoundaryState
        let restingArea = layout.thumbSize.width * layout.thumbSize.height

        #expect(boundaryState.clampedOffset == layout.mainAxisThumbInset)
        #expect(boundaryState.alignment == .leading)
        #expect(boundaryState.squashedSize.width < layout.thumbSize.width)
        #expect(boundaryState.squashedSize.height > layout.thumbSize.height)
        #expect(abs((boundaryState.squashedSize.width * boundaryState.squashedSize.height) - restingArea) < 0.001)
    }

    @Test("Preview centers over the track when track length is shorter than preview size")
    func shortTrackCentersPreview() {
        let dimensions = ColorSliderDimensions(length: 40.0, thickness: 10.0, previewSize: 60.0)

        let ltrStart = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: nil,
            previewSpacing: nil,
            layoutDirection: .leftToRight
        )
        #expect(ltrStart.previewMainAxisOffset == -10.0)
        #expect(abs(ltrStart.previewScaleAnchor.x - 0.25) < 0.001)

        let rtlStart = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: nil,
            previewSpacing: nil,
            layoutDirection: .rightToLeft
        )
        #expect(rtlStart.previewMainAxisOffset == -10.0)
        #expect(rtlStart.previewOffsetSize.width == 10.0)
        #expect(abs(rtlStart.previewScaleAnchor.x - 0.75) < 0.001)
    }

    @Test("Unmeasured frame-0 and sub-thumb tracks avoid negative edge shifts and preserve normalized value")
    func frameZeroAndSubThumbTrackBounds() {
        let frameZero = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.6,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: ColorSliderDimensions(length: 0.0, thickness: 24.0, previewSize: 60.0),
            previewPosition: nil,
            previewSpacing: nil
        )
        #expect(frameZero.thumbMainAxisBounds == nil)
        #expect(frameZero.liveThumbPosition == 0.0)
        #expect(frameZero.thumbPosition(for: 0.6) == 0.0)
        #expect(frameZero.previewMainAxisOffset == -30.0)
        #expect(frameZero.liveNormalizedColorPosition == 0.6)
        #expect(frameZero.normalizedValue(for: ColorSliderState()) == 0.6)
        #expect(frameZero.normalizedValue(forTrackLocation: CGPoint(x: 10.0, y: 10.0)) == 0.6)
        #expect(frameZero.snappedValue(for: .nan, snapsToColor: true) == 0.0)

        let subThumb = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.5,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: ColorSliderDimensions(length: 16.0, thickness: 24.0, previewSize: 0.0),
            previewPosition: nil,
            previewSpacing: nil
        )
        #expect(subThumb.thumbMainAxisBounds == nil)
        #expect(subThumb.liveThumbPosition == -4.0)
        #expect(subThumb.thumbPosition(for: 0.5) == -4.0)
        #expect(subThumb.previewScaleAnchor.x == 0.5)
    }

    @Test("Track size resolves main-axis length and cross-axis thickness for both orientations")
    func resolvedTrackSize() {
        let dimensions = ColorSliderDimensions(length: 180.0, thickness: 20.0)

        let horizontal = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.5,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: nil,
            previewSpacing: nil
        )
        #expect(horizontal.trackSize == CGSize(width: 180.0, height: 20.0))

        let vertical = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.5,
            axis: .vertical,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: nil,
            previewSpacing: nil
        )
        #expect(vertical.trackSize == CGSize(width: 20.0, height: 180.0))
    }

    @Test("clampedValue maps NaN to 0.0 and clamps infinities and out-of-range values to [0, 1]")
    func clampedValueEdgeCases() {
        #expect(ColorSliderLayout.clampedValue(.nan) == 0.0)
        #expect(ColorSliderLayout.clampedValue(-.infinity) == 0.0)
        #expect(ColorSliderLayout.clampedValue(.infinity) == 1.0)
        #expect(ColorSliderLayout.clampedValue(-0.25) == 0.0)
        #expect(ColorSliderLayout.clampedValue(0.4) == 0.4)
        #expect(ColorSliderLayout.clampedValue(1.25) == 1.0)
    }

    @Test("Thumbless layout collapses cross-axis extent and anchors preview to liveColorPosition")
    func thumblessLayoutAndPreviewAnchors() {
        let dimensions = ColorSliderDimensions(length: 100.0, thickness: 12.0, previewSize: 30.0)

        let leading = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: .top,
            previewSpacing: 10.0,
            thumbVisibility: .hidden
        )
        #expect(leading.resolvedCrossAxisLength == 12.0)
        #expect(leading.resolvedPreviewOffset == -31.0)
        #expect(leading.previewMainAxisOffset == 0.0)
        #expect(leading.previewScaleAnchor == UnitPoint(x: 0.0, y: 1.0))

        let trailing = ColorSliderLayout(
            state: ColorSliderState(),
            value: 1.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: .top,
            previewSpacing: 10.0,
            thumbVisibility: .hidden
        )
        #expect(trailing.previewMainAxisOffset == 70.0)
        #expect(trailing.previewScaleAnchor == UnitPoint(x: 1.0, y: 1.0))

        let rtlLeading = ColorSliderLayout(
            state: ColorSliderState(),
            value: 0.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: dimensions,
            previewPosition: .top,
            previewSpacing: 10.0,
            layoutDirection: .rightToLeft,
            thumbVisibility: .hidden
        )
        #expect(rtlLeading.previewScaleAnchor == UnitPoint(x: 1.0, y: 1.0))

        var trackScrubState = ColorSliderState()
        let startValue = leading.normalizedValue(forTrackLocation: CGPoint(x: 75.0, y: 6.0))
        trackScrubState.updateDrag(translation: 10.0, currentValue: startValue)
        #expect(abs(leading.normalizedValue(for: trackScrubState) - 0.85) < 0.0001)
    }

    @Test("Drag release velocity returns nil at outer boundaries and scales proportionally off-center")
    func dragReleaseInitialVelocityBehavior() throws {
        let dimensions = ColorSliderDimensions(length: 200.0, thickness: 20.0)
        let thumbStyle = ColorSliderThumbStyle.colorOutline(lineWidth: 2.0, padding: 4.0)

        func makeLayout(state: ColorSliderState, value: Double) -> ColorSliderLayout {
            ColorSliderLayout(
                state: state,
                value: value,
                axis: .horizontal,
                controlSize: .regular,
                dimensions: dimensions,
                previewPosition: nil,
                previewSpacing: nil,
                thumbStyle: thumbStyle,
                colorBlockCount: 4,
                allowsRubberBanding: true
            )
        }

        var outOfBoundsState = ColorSliderState()
        outOfBoundsState.updateDrag(translation: -40.0, currentValue: 0.125)
        let outOfBoundsLayout = makeLayout(state: outOfBoundsState, value: 0.0)
        #expect(outOfBoundsLayout.isThumbOutOfBounds)
        #expect(outOfBoundsLayout.dragReleaseInitialVelocity(for: 0.125, dragVelocity: 400.0) == nil)

        var centeredState = ColorSliderState()
        centeredState.updateDrag(translation: 50.0, currentValue: 0.125)
        let centeredLayout = makeLayout(state: centeredState, value: 0.375)
        #expect(!centeredLayout.isThumbOutOfBounds)
        #expect(centeredLayout.dragReleaseInitialVelocity(for: 0.375, dragVelocity: 400.0) == nil)

        var offCenterState = ColorSliderState()
        offCenterState.updateDrag(translation: 35.0, currentValue: 0.125)
        let offCenterLayout = makeLayout(state: offCenterState, value: 0.3)

        let stationary = try #require(
            offCenterLayout.dragReleaseInitialVelocity(for: 0.375, dragVelocity: 0.0)
        )
        let forwardDrag = try #require(
            offCenterLayout.dragReleaseInitialVelocity(for: 0.375, dragVelocity: 200.0)
        )
        let extremeFlick = try #require(
            offCenterLayout.dragReleaseInitialVelocity(for: 0.375, dragVelocity: 10_000.0)
        )
        let reverseDrag = try #require(
            offCenterLayout.dragReleaseInitialVelocity(for: 0.375, dragVelocity: -600.0)
        )
        let extremeReverse = try #require(
            offCenterLayout.dragReleaseInitialVelocity(for: 0.375, dragVelocity: -10_000.0)
        )
        let nonFinite = try #require(
            offCenterLayout.dragReleaseInitialVelocity(for: 0.375, dragVelocity: .nan)
        )

        #expect(stationary == ColorSliderDefaults.settleInitialVelocity)
        #expect(forwardDrag > stationary)
        #expect(extremeFlick == ColorSliderDefaults.dragReleaseVelocityRange.upperBound)
        #expect(reverseDrag < stationary)
        #expect(reverseDrag >= ColorSliderDefaults.dragReleaseVelocityRange.lowerBound)
        #expect(extremeReverse == ColorSliderDefaults.dragReleaseVelocityRange.lowerBound)
        #expect(nonFinite == stationary)
    }
}
