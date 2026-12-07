import SwiftUI
import Testing
@testable import Moonbeam

@Suite struct ColorSliderInteractionTests {
    private typealias Slider = ColorSlider<ColorSpectrum, ColorSliderPreview>

    @Test("Arrow, Home and End keys resolve actions for LTR and RTL")
    func keyPressResolution() {
        #expect(Slider.keyPressAction(for: .leftArrow, layoutDirection: .leftToRight, isEnabled: true) == .step(-1))
        #expect(Slider.keyPressAction(for: .rightArrow, layoutDirection: .leftToRight, isEnabled: true) == .step(1))
        #expect(Slider.keyPressAction(for: .leftArrow, layoutDirection: .rightToLeft, isEnabled: true) == .step(1))
        #expect(Slider.keyPressAction(for: .rightArrow, layoutDirection: .rightToLeft, isEnabled: true) == .step(-1))
        #expect(Slider.keyPressAction(for: .downArrow, layoutDirection: .leftToRight, isEnabled: true) == .step(-1))
        #expect(Slider.keyPressAction(for: .upArrow, layoutDirection: .rightToLeft, isEnabled: true) == .step(1))
        #expect(
            Slider.keyPressAction(for: .home, layoutDirection: .leftToRight, isEnabled: true) == .jumpToBoundary(0.0))
        #expect(
            Slider.keyPressAction(for: .end, layoutDirection: .rightToLeft, isEnabled: true) == .jumpToBoundary(1.0))
    }

    @Test("Disabled sliders and unhandled keys return nil")
    func disabledAndUnhandledKeys() {
        #expect(Slider.keyPressAction(for: .rightArrow, layoutDirection: .leftToRight, isEnabled: false) == nil)
        #expect(Slider.keyPressAction(for: .home, layoutDirection: .leftToRight, isEnabled: false) == nil)
        #expect(Slider.keyPressAction(for: .space, layoutDirection: .leftToRight, isEnabled: true) == nil)
        #expect(Slider.keyPressAction(for: .return, layoutDirection: .leftToRight, isEnabled: true) == nil)
    }

    @Test("Continuous stepping advances by step size and clamps to [0, 1]")
    func continuousSteppingAndClamping() {
        #expect(
            abs(Slider.stepValue(from: 0.5, by: 1, stepSize: 0.05, colorCount: 0, shouldSnapToColor: false) - 0.55)
                < 0.0001
        )
        #expect(
            abs(Slider.stepValue(from: 0.5, by: -1, stepSize: 0.05, colorCount: 0, shouldSnapToColor: false) - 0.45)
                < 0.0001
        )
        #expect(Slider.stepValue(from: 0.02, by: -1, stepSize: 0.05, colorCount: 0, shouldSnapToColor: false) == 0.0)
        #expect(Slider.stepValue(from: 0.98, by: 1, stepSize: 0.05, colorCount: 0, shouldSnapToColor: false) == 1.0)
        #expect(
            abs(Slider.stepValue(from: 0.2, by: 1, stepSize: 0.05, colorCount: 4, shouldSnapToColor: false) - 0.25)
                < 0.0001
        )
    }

    @Test("Discrete snapped stepping moves between block centers and clamps at ends")
    func discreteSnappedStepping() {
        #expect(Slider.stepValue(from: 0.125, by: 1, stepSize: 0.05, colorCount: 4, shouldSnapToColor: true) == 0.375)
        #expect(Slider.stepValue(from: 0.375, by: -1, stepSize: 0.05, colorCount: 4, shouldSnapToColor: true) == 0.125)
        #expect(Slider.stepValue(from: 0.0, by: -1, stepSize: 0.05, colorCount: 4, shouldSnapToColor: true) == 0.125)
        #expect(Slider.stepValue(from: 1.0, by: 1, stepSize: 0.05, colorCount: 4, shouldSnapToColor: true) == 0.875)
    }

    @Test("Boundary jumps resolve endpoints for continuous and discrete snapped sliders")
    func boundaryJumps() {
        #expect(Slider.jumpToBoundary(0.0, colorCount: 0, shouldSnapToColor: false) == 0.0)
        #expect(Slider.jumpToBoundary(1.0, colorCount: 0, shouldSnapToColor: false) == 1.0)
        #expect(Slider.jumpToBoundary(0.0, colorCount: 4, shouldSnapToColor: false) == 0.0)
        #expect(Slider.jumpToBoundary(1.0, colorCount: 4, shouldSnapToColor: false) == 1.0)
        #expect(Slider.jumpToBoundary(0.0, colorCount: 4, shouldSnapToColor: true) == 0.125)
        #expect(Slider.jumpToBoundary(1.0, colorCount: 4, shouldSnapToColor: true) == 0.875)
    }
}
