import Testing
@testable import Moonbeam
import SwiftUI

private struct CustomFunctionProvider: ColorSliderProvider {
    let colorTrack: ColorSliderTrack = .shader { _, _ in
        var shader = Shader(function: .init(library: .bundle(.module), name: "gradientShader"), arguments: [])
        shader.dithersColor = true
        return shader
    }

    func color(at position: Double, in environment: EnvironmentValues) -> Color {
        let clampedRatio = max(0.0, min(1.0, position))
        return Color(red: clampedRatio, green: 1.0 - clampedRatio, blue: 0.5)
    }
}

@Suite struct ColorSliderProviderTests {
    @Test("Evaluate colors across normalized positions")
    func functionProviderEvaluation() {
        let provider = CustomFunctionProvider()

        #expect(provider.color(at: 0.0) == Color(red: 0.0, green: 1.0, blue: 0.5))
        #expect(provider.color(at: 0.25) == Color(red: 0.25, green: 0.75, blue: 0.5))
        #expect(provider.color(at: 0.5) == Color(red: 0.5, green: 0.5, blue: 0.5))
        #expect(provider.color(at: 1.0) == Color(red: 1.0, green: 0.0, blue: 0.5))
    }

    @Test("Clamp out-of-bounds positions")
    func functionProviderClamping() {
        let provider = CustomFunctionProvider()

        #expect(provider.color(at: -0.5) == Color(red: 0.0, green: 1.0, blue: 0.5))
        #expect(provider.color(at: 1.5) == Color(red: 1.0, green: 0.0, blue: 0.5))
    }

    @Test("Convert into center-sampled hard-edge stops")
    func functionProviderHardEdgeConversion() {
        let provider = CustomFunctionProvider()
        let hardEdge = provider.hardEdge(into: 4)

        #expect(hardEdge.colors.count == 4)
        #expect(hardEdge.colors[0] == Color(red: 0.125, green: 0.875, blue: 0.5))
        #expect(hardEdge.colors[1] == Color(red: 0.375, green: 0.625, blue: 0.5))
        #expect(hardEdge.colors[2] == Color(red: 0.625, green: 0.375, blue: 0.5))
        #expect(hardEdge.colors[3] == Color(red: 0.875, green: 0.125, blue: 0.5))
    }

    @MainActor
    @Test("Dot-syntax static factories infer ColorSliderProvider types")
    func dotSyntaxProviderFactories() {
        let binding = Binding.constant(0.5)

        let hsbSlider = ColorSlider(value: binding, colorProvider: .hsb)
        let oklchSlider = ColorSlider(value: binding, colorProvider: .oklch)
        let customOklchSlider = ColorSlider(value: binding, colorProvider: .oklch(lightness: 0.7))
        let gradientSlider = ColorSlider(
            value: binding,
            colorProvider: .gradient([.orange, .blue], colorSpace: .oklch)
        )
        let hardEdgeSlider = ColorSlider(
            value: binding,
            colorProvider: .hardEdge([.red, .green, .blue])
        )

        #expect(hsbSlider.colorProvider == ColorSpectrum.hsb)
        #expect(hsbSlider.colorProvider == ColorSpectrum.hsb())
        #expect(oklchSlider.colorProvider == ColorSpectrum.oklch)
        #expect(oklchSlider.colorProvider == ColorSpectrum.oklch())
        #expect(customOklchSlider.colorProvider == ColorSpectrum.oklch(lightness: 0.7))
        #expect(gradientSlider.colorProvider == ColorGradient(colors: [.orange, .blue], colorSpace: .oklch))
        #expect(hardEdgeSlider.colorProvider == HardEdgeColors(colors: [.red, .green, .blue]))
    }
}
