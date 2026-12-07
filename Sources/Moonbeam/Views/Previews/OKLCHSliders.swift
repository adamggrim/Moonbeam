#if DEBUG
import SwiftUI

#Preview("Horizontal Oklch spectrum slider") {
    let spectrum = ColorSpectrum.oklch(startHue: 0.0, endHue: 1.0)

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: spectrum,
            axis: .horizontal
        )
    }
}

#Preview("Oklch spectrum: Display P3 and sRGB") {
    let p3Spectrum = ColorSpectrum.oklch(
        lightness: 0.7,
        chroma: 0.3,
        startHue: 0.0,
        endHue: 1.0,
        gamut: .displayP3
    )
    let sRGBSpectrum = ColorSpectrum.oklch(
        lightness: 0.7,
        chroma: 0.3,
        startHue: 0.0,
        endHue: 1.0,
        gamut: .sRGB
    )

    PreviewContainer { _, progress in
        VStack(spacing: 32) {
            ColorSlider(
                value: progress,
                colorProvider: p3Spectrum,
                axis: .horizontal
            )
            ColorSlider(
                value: progress,
                colorProvider: sRGBSpectrum,
                axis: .horizontal
            )
        }
    }
}
#endif
