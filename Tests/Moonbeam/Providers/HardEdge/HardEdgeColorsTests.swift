import Testing
@testable import Moonbeam
import SwiftUI

@Suite struct HardEdgeColorsTests {
    @Test("Hard-edge modifier validates bounds")
    func boundsValidation() {
        let gradient = ColorGradient(colors: [.black, .white])

        let edgeZero = gradient.hardEdge(into: 0)
        let edgeOne = gradient.hardEdge(into: 1)

        #expect(edgeZero.colors.isEmpty)
        #expect(edgeOne.colors.isEmpty)
    }

    @Test("Hard-edge modifier converts array")
    func modifierConversion() {
        let gradient = ColorGradient(colors: [.black, .white])
        let hardEdgeProvider = gradient.hardEdge(into: 4)

        #expect(hardEdgeProvider.colors.count == 4)

        guard case .array(let sourceColors) = hardEdgeProvider.colorSource else {
            Issue.record("Expected converted color source to be a discrete array.")
            return
        }

        #expect(sourceColors.count == 4)
    }

    @Test("Hard-edge modifier preserves existing color arrays")
    func arrayBypass() {
        let initialColors: [Color] = [.red, .blue, .green]
        let originalProvider = HardEdgeColors(colors: initialColors)

        let modifiedProvider = originalProvider.hardEdge(into: 10)

        // Return the original array when the source was already hard-edge.
        #expect(modifiedProvider.colors.count == 3)
    }

    @Test("Hard-edge modifier resolves dynamic colors using the provided EnvironmentValues")
    func dynamicColorEnvironmentResolution() {
        let gradient = ColorGradient(colors: [.primary, .primary], colorSpace: .oklch)

        var lightEnvironment = EnvironmentValues()
        lightEnvironment.colorScheme = .light

        var darkEnvironment = EnvironmentValues()
        darkEnvironment.colorScheme = .dark

        let lightHardEdge = gradient.hardEdge(into: 4, in: lightEnvironment)
        let darkHardEdge = gradient.hardEdge(into: 4, in: darkEnvironment)

        let lightLab = ColorSpaceConverter.colorToOklab(lightHardEdge.colors[0], in: lightEnvironment)
        let darkLab = ColorSpaceConverter.colorToOklab(darkHardEdge.colors[0], in: darkEnvironment)

        #expect(lightHardEdge.colors.count == 4)
        #expect(darkHardEdge.colors.count == 4)
        #expect(lightLab.L < 0.2)
        #expect(darkLab.L > 0.8)
    }
}
