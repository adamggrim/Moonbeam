import Testing
@testable import Moonbeam
import SwiftUI

@Suite struct ColorSliderViewModifiersTests {
    @Test("Thumb style resolves to colorOutline for hard-edge sliders and standard for continuous sliders")
    func thumbStyleDefaultResolution() {
        #expect(ColorSliderThumbStyle.resolved(nil, colorCount: 0) == .standard)
        #expect(ColorSliderThumbStyle.resolved(nil, colorCount: 6) == .colorOutline())
    }

    @Test("Explicit thumb style overrides default resolution")
    func explicitThumbStyleOverridesDefault() {
        #expect(ColorSliderThumbStyle.resolved(.standard, colorCount: 6) == .standard)
        #expect(
            ColorSliderThumbStyle.resolved(.colorOutline(lineWidth: 3.0, padding: 6.0), colorCount: 0)
                == .colorOutline(lineWidth: 3.0, padding: 6.0)
        )
    }

    @Test("ShapeStroke uses default line width when omitted")
    func shapeStrokeDefaultLineWidth() {
        let defaultStroke = ShapeStroke(.white)
        let customStroke = ShapeStroke(.secondary, lineWidth: 2.5)

        #expect(defaultStroke.lineWidth == ColorSliderDefaults.strokeLineWidth)
        #expect(customStroke.lineWidth == 2.5)
    }

    @Test("Tap-to-seek defaults to true for hard-edge sliders and false for continuous sliders")
    func tapToSeekDefaultResolution() {
        #expect(ColorSlider<Spectrum<HSB>, ColorPreviewView>.resolvedTapToSeek(nil, colorCount: 0) == false)
        #expect(ColorSlider<HardEdgeColors, ColorPreviewView>.resolvedTapToSeek(nil, colorCount: 6) == true)
    }

    @Test("Explicit tap-to-seek overrides default resolution")
    func explicitTapToSeekOverridesDefault() {
        #expect(ColorSlider<Spectrum<HSB>, ColorPreviewView>.resolvedTapToSeek(true, colorCount: 0) == true)
        #expect(ColorSlider<HardEdgeColors, ColorPreviewView>.resolvedTapToSeek(false, colorCount: 6) == false)
    }
}
