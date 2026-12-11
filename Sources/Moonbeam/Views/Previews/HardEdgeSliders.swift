#if DEBUG
import SwiftUI

#Preview("Horizontal explicit hard-edge slider") {
    let colorProvider = HardEdgeColors(colors: [.green, .yellow, .orange, .red, .purple, .blue])

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: colorProvider,
            axis: .horizontal
        )
    }
}

#Preview("Horizontal explicit hard-edge slider with custom outline and tap-to-seek") {
    let colorProvider = HardEdgeColors(colors: [.green, .yellow, .orange, .red, .purple, .blue])

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: colorProvider,
            axis: .horizontal
        )
        .colorSliderThumbStyle(.colorOutline(lineWidth: 3, padding: 4))
        .colorSliderAllowsTapToSeek()
    }
}

#Preview("Vertical explicit hard-edge slider") {
    let colorProvider = HardEdgeColors(colors: [.green, .yellow, .orange, .red, .purple, .blue])

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: colorProvider,
            axis: .vertical
        )
    }
}

#Preview("Horizontal hard-edge HSB spectrum slider with bend sections") {
    let colorProvider = ColorSpectrum.hsb(
        saturationBends: [
            .twoWay(startHue: 120.0 / 360, endHue: 240.0 / 360, target: 0.3)
        ],
        brightnessBends: [
            .twoWay(startHue: 200.0 / 360, endHue: 300.0 / 360, target: 0.4)
        ]
    ).hardEdge(into: 8)

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: colorProvider,
            axis: .horizontal
        )
    }
}
#endif
