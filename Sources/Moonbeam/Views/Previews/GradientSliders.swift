#if DEBUG
import SwiftUI

#Preview("Horizontal RGB gradient slider") {
    let gradient = ColorGradient(colors: [.orange, .blue], colorSpace: .rgb)

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: gradient,
            axis: .horizontal
        )
    }
}

#Preview("Horizontal Oklab gradient slider") {
    let gradient = ColorGradient(colors: [.blue, .red], colorSpace: .oklab)

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: gradient,
            axis: .horizontal
        )
    }
}

#Preview("Horizontal Oklch gradient slider") {
    let gradient = ColorGradient(colors: [.purple, .white], colorSpace: .oklch)

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: gradient,
            axis: .horizontal
        )
    }
}

#Preview("Horizontal gradient slider with custom dimensions") {
    let gradient = ColorGradient(colors: [.green, .yellow])

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: gradient,
            axis: .horizontal
        )
        .colorSliderDimensions(
            length: 200,
            thickness: 40,
            previewSize: 100
        )
        .colorSliderPreviewPosition(.topLeading, spacing: 20)
    }
}

#Preview("Oklch gradient: Display P3 and sRGB") {
    let p3Red = Color(.displayP3, red: 1.0, green: 0.0, blue: 0.0)
    let p3Green = Color(.displayP3, red: 0.0, green: 1.0, blue: 0.0)
    let p3Gradient = ColorGradient(
        colors: [p3Red, p3Green],
        colorSpace: .oklch,
        gamut: .displayP3
    )
    let sRGBGradient = ColorGradient(
        colors: [p3Red, p3Green],
        colorSpace: .oklch,
        gamut: .sRGB
    )

    PreviewContainer { _, progress in
        VStack(spacing: 32) {
            ColorSlider(
                value: progress,
                colorProvider: p3Gradient,
                axis: .horizontal
            )
            ColorSlider(
                value: progress,
                colorProvider: sRGBGradient,
                axis: .horizontal
            )
        }
    }
}
#endif
