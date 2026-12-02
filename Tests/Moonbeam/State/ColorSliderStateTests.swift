import Testing
@testable import Moonbeam
import Foundation

@Suite struct ColorSliderStateTests {
    @Test("Thumb drag clamps to the minimum track bounds")
    func thumbClampsToMinimumBounds() {
        var state = ColorSliderState()
        state.updateDrag(translation: -500.0, currentValue: 0.1)

        let layout = ColorSliderLayout(
            state: state,
            value: 0.1,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: ColorSliderDimensions(length: 300.0),
            previewPosition: nil,
            previewSpacing: nil
        )

        #expect(layout.liveColorPosition == 0.0)
    }

    @Test("Thumb drag clamps to the maximum track bounds")
    func thumbClampsToMaximumBounds() {
        var state = ColorSliderState()
        state.updateDrag(translation: 500.0, currentValue: 0.9)

        let layout = ColorSliderLayout(
            state: state,
            value: 0.9,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: ColorSliderDimensions(length: 300.0),
            previewPosition: nil,
            previewSpacing: nil
        )

        #expect(layout.liveColorPosition == 300.0)
    }

    @Test("Drag updates live translation and clamps color position")
    func dragTranslationAndClamping() {
        var state = ColorSliderState()
        state.updateDrag(translation: 20.0, currentValue: 0.5)

        let layout = ColorSliderLayout(
            state: state,
            value: 0.5,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: ColorSliderDimensions(length: 100.0, thickness: 10.0),
            previewPosition: nil,
            previewSpacing: nil
        )

        #expect(state.isDragging == true)
        #expect(state.liveContainerDrag == 20.0)
        #expect(layout.liveContainerThumbDrag == 65.0)
        #expect(layout.liveColorPosition == 70.0)

        state.finalizeDrag()

        #expect(state.isDragging == false)
    }

    @Test("Zero-length layout clamps color and thumb positions")
    func zeroLengthLayoutBounds() {
        var state = ColorSliderState()
        state.updateDrag(translation: 100.0, currentValue: 0.0)

        let layout = ColorSliderLayout(
            state: state,
            value: 0.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: ColorSliderDimensions(length: 0.0, thickness: 10.0),
            previewPosition: nil,
            previewSpacing: nil
        )

        #expect(state.isDragging == true)
        #expect(state.liveContainerDrag == 100.0)

        // The color position clamps to the track length, which is 0.0.
        #expect(layout.liveColorPosition == 0.0)

        // The thumb position clamps to the track length (0.0) minus the thumb
        // thickness (10.0).
        #expect(layout.liveThumbPosition == -10.0)

        state.finalizeDrag()

        #expect(state.isDragging == false)
    }

    @Test("Tap-to-seek defers 1:1 scrubbing and boundary rubber banding until movement exceeds slop")
    func trackSeekTransitionsToScrubbingAfterSlop() {
        var state = ColorSliderState()
        state.beginTrackSeek(at: 0.0)

        let seekingLayout = ColorSliderLayout(
            state: state,
            value: 0.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: ColorSliderDimensions(length: 100.0, thickness: 10.0),
            previewPosition: nil,
            previewSpacing: nil,
            rubberBanding: true
        )

        #expect(state.isDragging == true)
        #expect(state.isScrubbing == false)
        #expect(seekingLayout.liveThumbPosition == 0.0)

        let movedUnderSlop = state.updateTrackDrag(translation: -2.0, slop: 4.0)
        #expect(movedUnderSlop == false)
        #expect(state.isScrubbing == false)
        #expect(state.liveContainerDrag == 0.0)

        let movedPastSlop = state.updateTrackDrag(translation: -10.0, slop: 4.0)
        #expect(movedPastSlop == true)
        #expect(state.isScrubbing == true)
        #expect(state.liveContainerDrag == -10.0)

        let scrubbingLayout = ColorSliderLayout(
            state: state,
            value: 0.0,
            axis: .horizontal,
            controlSize: .regular,
            dimensions: ColorSliderDimensions(length: 100.0, thickness: 10.0),
            previewPosition: nil,
            previewSpacing: nil,
            rubberBanding: true
        )
        #expect(scrubbingLayout.liveThumbPosition < 0.0)

        state.finalizeDrag()
        #expect(state.isDragging == false)
        #expect(state.isScrubbing == false)
    }
}
