#if DEBUG
import SwiftUI

#Preview("Horizontal HSB spectrum slider") {
    let spectrum = ColorSpectrum.hsb

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: spectrum,
            axis: .horizontal
        )
    }
}

#Preview("Vertical HSB spectrum slider (custom shapes)") {
    let spectrum = ColorSpectrum.hsb(
        startSections: [.black],
        endSections: [.white]
    )

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: spectrum,
            axis: .vertical
        )
        .colorSliderStyle(
            .automatic
                .trackShape(Rectangle())
                .trackStroke(.white, lineWidth: 2)
                .thumbShape(Rectangle())
                .thumbStroke(.white, lineWidth: 2)
                .previewShape(Circle())
                .previewStroke(.white, lineWidth: 2)
        )
    }
}

#Preview("Horizontal HSB spectrum slider with bend sections") {
    let spectrum = ColorSpectrum.hsb(
        saturationBends: [
            .oneWay(startHue: 0.0, endHue: 40.0 / 360, target: 0.5),
            .twoWay(startHue: 200.0 / 360, endHue: 280.0 / 360, target: 0.3)
        ]
    )

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: spectrum,
            axis: .horizontal
        )
    }
}

#Preview("Horizontal HSB spectrum slider with simultaneous bends") {
    let spectrum = ColorSpectrum.hsb(
        saturationBends: [
            .twoWay(startHue: 120.0 / 360, endHue: 240.0 / 360, target: 0.3)
        ],
        brightnessBends: [
            .twoWay(startHue: 200.0 / 360, endHue: 300.0 / 360, target: 0.4)
        ]
    )

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: spectrum,
            axis: .horizontal
        )
    }
}

#Preview("Horizontal HSB spectrum slider with monochrome sections") {
    let spectrum = ColorSpectrum.hsb(
        startSections: [.black, .white],
        endSections: [.black, .white]
    )

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: spectrum,
            axis: .horizontal
        )
    }
}

#Preview("Horizontal HSB spectrum slider with circle thumb") {
    let spectrum = ColorSpectrum.hsb(
        startSections: [.black],
        endSections: [.white]
    )

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: spectrum,
            axis: .horizontal
        )
        .colorSliderStyle(.automatic.thumbShape(Circle()))
        .colorSliderThumbDimensions(length: 25)
    }
}

#Preview("Vertical HSB spectrum slider with circle thumb") {
    let spectrum = ColorSpectrum.hsb(
        startSections: [.black],
        endSections: [.white]
    )

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: spectrum,
            axis: .vertical
        )
        .colorSliderStyle(.automatic.thumbShape(Circle()))
        .colorSliderThumbDimensions(length: 25)
    }
}

#Preview("Horizontal HSB spectrum slider with Liquid Glass disabled") {
    let spectrum = ColorSpectrum.hsb

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: spectrum,
            axis: .horizontal
        )
        .colorSliderStyle(.automatic.liquidGlassThumb(.disabled))
    }
}

#Preview("Vertical thumbless scrub-anywhere slider") {
    let spectrum = ColorSpectrum.hsb(
        startSections: [.black],
        endSections: [.white]
    )

    PreviewContainer { _, progress in
        ColorSlider(
            value: progress,
            colorProvider: spectrum,
            axis: .vertical
        )
        .colorSliderThumbVisibility(.hidden)
        .colorSliderTrackDimensions(length: 260, thickness: 12)
        .colorSliderStyle(.automatic.trackStroke(.white, lineWidth: 2))
    }
}

#Preview("HSB spectrum: Display P3 and sRGB") {
    let p3Spectrum = ColorSpectrum.hsb(gamut: .displayP3)
    let sRGBSpectrum = ColorSpectrum.hsb(gamut: .sRGB)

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
