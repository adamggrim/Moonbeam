import Testing
@testable import Moonbeam
import Foundation

@Suite struct BendSectionTests {
    @Test("Bend section calculates standard hue distance")
    func standardHueDistance() {
        let distance = ColorSpectrum.BendSection.oneWay(startHue: 0.2, endHue: 0.5, target: 0.5).hueCount
        #expect(distance == 0.3)
    }

    @Test("Bend section calculates wide hue distance across more than half the spectrum")
    func wideHueDistance() {
        let distance = ColorSpectrum.BendSection.oneWay(startHue: 0.9, endHue: 0.1, target: 0.5).hueCount
        #expect(abs(distance - 0.8) < 0.0001)
    }
}
