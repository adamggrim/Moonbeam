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
            abs(Slider.stepValue(from: 0.5, by: 1, stepSize: 0.05, discreteColorCount: 0, shouldSnapToColor: false) - 0.55)
                < 0.0001
        )
        #expect(
            abs(Slider.stepValue(from: 0.5, by: -1, stepSize: 0.05, discreteColorCount: 0, shouldSnapToColor: false) - 0.45)
                < 0.0001
        )
        #expect(Slider.stepValue(from: 0.02, by: -1, stepSize: 0.05, discreteColorCount: 0, shouldSnapToColor: false) == 0.0)
        #expect(Slider.stepValue(from: 0.98, by: 1, stepSize: 0.05, discreteColorCount: 0, shouldSnapToColor: false) == 1.0)
        #expect(
            abs(Slider.stepValue(from: 0.2, by: 1, stepSize: 0.05, discreteColorCount: 4, shouldSnapToColor: false) - 0.25)
                < 0.0001
        )
    }

    @Test("Discrete snapped stepping moves between block centers and clamps at ends")
    func discreteSnappedStepping() {
        #expect(Slider.stepValue(from: 0.125, by: 1, stepSize: 0.05, discreteColorCount: 4, shouldSnapToColor: true) == 0.375)
        #expect(Slider.stepValue(from: 0.375, by: -1, stepSize: 0.05, discreteColorCount: 4, shouldSnapToColor: true) == 0.125)
        #expect(Slider.stepValue(from: 0.0, by: -1, stepSize: 0.05, discreteColorCount: 4, shouldSnapToColor: true) == 0.125)
        #expect(Slider.stepValue(from: 1.0, by: 1, stepSize: 0.05, discreteColorCount: 4, shouldSnapToColor: true) == 0.875)
    }

    @Test("Boundary jumps resolve endpoints for continuous and discrete snapped sliders")
    func boundaryJumps() {
        #expect(Slider.jumpToBoundary(0.0, discreteColorCount: 0, shouldSnapToColor: false) == 0.0)
        #expect(Slider.jumpToBoundary(1.0, discreteColorCount: 0, shouldSnapToColor: false) == 1.0)
        #expect(Slider.jumpToBoundary(0.0, discreteColorCount: 4, shouldSnapToColor: false) == 0.0)
        #expect(Slider.jumpToBoundary(1.0, discreteColorCount: 4, shouldSnapToColor: false) == 1.0)
        #expect(Slider.jumpToBoundary(0.0, discreteColorCount: 4, shouldSnapToColor: true) == 0.125)
        #expect(Slider.jumpToBoundary(1.0, discreteColorCount: 4, shouldSnapToColor: true) == 0.875)
    }

    @Test("Non-finite values clamp safely in stepping, boundary jumps and accessibility formatting")
    func nonFiniteValueSafety() {
        #expect(Slider.stepValue(from: .nan, by: 1, stepSize: 0.05, discreteColorCount: 4, shouldSnapToColor: true) == 0.375)
        #expect(
            abs(
                Slider.stepValue(from: .nan, by: 1, stepSize: .nan, discreteColorCount: 0, shouldSnapToColor: false)
                    - ColorSliderDefaults.accessibilityStep
            ) < 0.0001
        )
        #expect(Slider.jumpToBoundary(.nan, discreteColorCount: 4, shouldSnapToColor: true) == 0.125)
        #expect(
            Slider.formattedAccessibilityValue(
                value: .nan,
                colorName: nil,
                discreteColorCount: 4,
                positionVisibility: .automatic,
                formatter: nil
            ) == "1 of 4"
        )
        #expect(
            Slider.formattedAccessibilityValue(
                value: .nan,
                colorName: nil,
                discreteColorCount: 0,
                positionVisibility: .automatic,
                formatter: nil
            ) == 0.0.formatted(.percent)
        )
        #expect(
            Slider.formattedAccessibilityValue(
                value: -0.5,
                colorName: nil,
                discreteColorCount: 0,
                positionVisibility: .automatic,
                formatter: nil
            ) == 0.0.formatted(.percent)
        )
        #expect(
            Slider.formattedAccessibilityValue(
                value: 1.5,
                colorName: nil,
                discreteColorCount: 0,
                positionVisibility: .automatic,
                formatter: nil
            ) == 1.0.formatted(.percent)
        )
        #expect(
            Slider.formattedAccessibilityValue(
                value: .infinity,
                colorName: nil,
                discreteColorCount: 0,
                positionVisibility: .automatic,
                formatter: nil
            ) == 1.0.formatted(.percent)
        )
    }

    @MainActor
    @Test("Range bindings normalize and denormalize floating-point values across custom bounds")
    func customRangeBindings() {
        var degrees: Double = 90.0
        let degreesBinding = Binding(get: { degrees }, set: { degrees = $0 })
        let normalizedDegrees = Slider.normalizedBinding(for: degreesBinding, in: 0.0...360.0)

        #expect(abs(normalizedDegrees.wrappedValue - 0.25) < 0.0001)
        normalizedDegrees.wrappedValue = 0.75
        #expect(abs(degrees - 270.0) < 0.0001)
        normalizedDegrees.wrappedValue = 1.5
        #expect(degrees == 360.0)
        normalizedDegrees.wrappedValue = -0.5
        #expect(degrees == 0.0)

        var offset: CGFloat = 0.0
        let offsetBinding = Binding(get: { offset }, set: { offset = $0 })
        let normalizedOffset = Slider.normalizedBinding(for: offsetBinding, in: -10.0...10.0)

        #expect(abs(normalizedOffset.wrappedValue - 0.5) < 0.0001)
        normalizedOffset.wrappedValue = 0.0
        #expect(offset == -10.0)
        normalizedOffset.wrappedValue = 1.0
        #expect(offset == 10.0)

        var degenerate: Float = 5.0
        let degenerateBinding = Binding(get: { degenerate }, set: { degenerate = $0 })
        let normalizedDegenerate = Slider.normalizedBinding(for: degenerateBinding, in: 5.0...5.0)
        #expect(normalizedDegenerate.wrappedValue == 0.0)
        normalizedDegenerate.wrappedValue = 0.8
        #expect(degenerate == 5.0)

        var unbounded: Double = 42.0
        let unboundedBinding = Binding(get: { unbounded }, set: { unbounded = $0 })
        let normalizedUnbounded = Slider.normalizedBinding(for: unboundedBinding, in: 0.0...Double.infinity)
        #expect(normalizedUnbounded.wrappedValue == 0.0)
        normalizedUnbounded.wrappedValue = 0.5
        #expect(unbounded == 42.0)
        normalizedUnbounded.wrappedValue = 0.0
        #expect(unbounded == 42.0)

        var selectedColor: Color = .clear
        let selectionBinding = Binding(get: { selectedColor }, set: { selectedColor = $0 })
        let slider = ColorSlider(
            value: degreesBinding,
            in: 0.0...360.0,
            selection: selectionBinding,
            provider: .oklch
        )
        #expect(slider.value == 0.0)
    }

    @Test("Default accessibility label falls back to Color Slider")
    func defaultAccessibilityLabelFallback() {
        #expect(Slider.defaultAccessibilityLabel == "Color Slider")
    }
}
