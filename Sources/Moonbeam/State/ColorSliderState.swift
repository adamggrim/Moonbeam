import SwiftUI

/// A state structure that isolates the drag gesture properties.
internal struct ColorSliderState {
    var isDragging: Bool = false
    /// Whether the active gesture is tracking finger movement 1:1 rather than
    /// completing a tap-to-seek.
    var isScrubbing: Bool = false
    var dragStartValue: Double? = nil
    var liveContainerDrag: CGFloat = .zero

    mutating func updateDrag(translation: CGFloat, currentValue: Double) {
        isDragging = true
        isScrubbing = true

        if dragStartValue == nil {
            dragStartValue = currentValue
        }
        liveContainerDrag = translation
    }

    mutating func beginTrackSeek(at targetValue: Double) {
        isDragging = true
        isScrubbing = false
        dragStartValue = targetValue
        liveContainerDrag = .zero
    }

    /// Transitions a tap-to-seek into 1:1 scrubbing once finger movement reaches
    /// `slop`, returning `true` when `liveContainerDrag` was updated.
    @discardableResult
    mutating func updateTrackDrag(translation: CGFloat, slop: CGFloat) -> Bool {
        guard isDragging else { return false }

        if !isScrubbing {
            guard abs(translation) >= slop else { return false }
            isScrubbing = true
        }

        liveContainerDrag = translation
        return true
    }

    mutating func finalizeDrag() {
        isDragging = false
        isScrubbing = false
        dragStartValue = nil
        liveContainerDrag = .zero
    }
}
