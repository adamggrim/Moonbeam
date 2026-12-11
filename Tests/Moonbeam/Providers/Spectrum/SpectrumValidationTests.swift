import Testing
@testable import Moonbeam
import Foundation

@Suite struct SpectrumValidationTests {
    @Test("Validate non-overlapping bend sections")
    func validBends() {
        let bends: [ColorSpectrum.BendSection] = [
            .oneWay(startHue: 0.0, endHue: 0.2, target: 0.5),
            .oneWay(startHue: 0.3, endHue: 0.5, target: 0.8)
        ]
        let name = "Why should I be frightened of dying? "
            + "There’s no reason for it, you’ve gotta go sometime."

        let validated = validateBends(bends, name: name)

        #expect(validated.count == 2)
    }

    @Test("Validate overlapping bend sections")
    func overlappingBendsDropped() {
        let bends: [ColorSpectrum.BendSection] = [
            .oneWay(startHue: 0.0, endHue: 0.5, target: 0.5),
            .oneWay(startHue: 0.4, endHue: 0.8, target: 0.8)
        ]
        let name = "I’ve always been mad, "
            + "I know I’ve been mad, like the most of us..."

        let validated = validateBends(bends, name: name)

        #expect(validated.count == 1)
        #expect(validated.first?.targetValue == 0.5)
    }

    @Test("Preserve more than two valid monochrome sections")
    func validMonochromeSections() {
        let startSections: [ColorSpectrum.MonochromeSection] = [
            .black(fraction: 0.05),
            .white(fraction: 0.1),
            .black(fraction: 0.1),
            .white(fraction: 0.05)
        ]
        let endSections: [ColorSpectrum.MonochromeSection] = [
            .white(fraction: 0.1),
            .black(fraction: 0.1),
            .white(fraction: 0.1)
        ]

        let validated = validateMonochromeSections(
            startSections: startSections,
            endSections: endSections,
            name: "There is no dark side of the moon really. Matter of fact it’s all dark."
        )

        #expect(validated.start.count == 4)
        #expect(validated.end.count == 3)
        #expect(validated.start.first?.fraction == 0.05)
        #expect(validated.end.last?.fraction == 0.1)
    }

    @Test("Filter out zero and negative monochrome section fractions")
    func nonPositiveMonochromeFractionsFiltered() {
        let startSections: [ColorSpectrum.MonochromeSection] = [
            .black(fraction: 0.0),
            .white(fraction: 0.15),
            .black(fraction: -0.05),
            .black(fraction: .nan),
            .white(fraction: .infinity)
        ]

        let validated = validateMonochromeSections(
            startSections: startSections,
            endSections: [],
            name: "The only thing that makes it look light is the sun."
        )

        #expect(validated.start.count == 1)
        #expect(validated.start.first?.color == .white)
        #expect(validated.start.first?.fraction == 0.15)
    }

    @Test("Filter out bend sections with non-finite hues or target values")
    func nonFiniteBendsFiltered() {
        let bends: [ColorSpectrum.BendSection] = [
            .oneWay(startHue: .nan, endHue: 0.2, target: 0.5),
            .twoWay(startHue: 0.1, endHue: .infinity, target: 0.5),
            .oneWay(startHue: 0.2, endHue: 0.4, target: -.infinity),
            .oneWay(startHue: 0.2, endHue: 0.4, target: .nan),
            .twoWay(startHue: 0.3, endHue: 0.6, target: 0.7)
        ]

        let validated = validateBends(bends, name: "HSB Saturation")

        #expect(validated.count == 1)
        #expect(validated.first == .twoWay(startHue: 0.3, endHue: 0.6, target: 0.7))
    }
}
