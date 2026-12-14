import Testing
@testable import Moonbeam
import Foundation

@Suite struct BendSectionTests {
    @Test("Bend section calculates standard hue span")
    func standardHueSpan() {
        let span = ColorSpectrum.BendSection.oneWay(startHue: 0.2, endHue: 0.5, target: 0.5).hueSpan
        #expect(span == 0.3)
    }

    @Test("Bend section calculates wide hue span across more than half the spectrum")
    func wideHueSpan() {
        let span = ColorSpectrum.BendSection.oneWay(startHue: 0.9, endHue: 0.1, target: 0.5).hueSpan
        #expect(abs(span - 0.8) < 0.0001)
    }
}
