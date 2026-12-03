#if DEBUG
import SwiftUI

#Preview("Horizontal HSB spectrum slider") {
    let spectrum = Spectrum<HSB>()

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: spectrum,
            axis: .horizontal
        )
    }
}

#Preview("Vertical HSB spectrum slider (custom shapes)") {
    let spectrum = Spectrum<HSB>(
        startSections: [BlackSection()],
        endSections: [WhiteSection()]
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
    let spectrum = Spectrum<HSB>(
        saturationBends: {
            OneWayBend(startHue: 0.0, endHue: 40.0 / 360, target: 0.5)
            TwoWayBend(startHue: 200.0 / 360, endHue: 280.0 / 360, target: 0.3)
        }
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
    let spectrum = Spectrum<HSB>(
        saturationBends: {
            TwoWayBend(startHue: 120.0 / 360, endHue: 240.0 / 360, target: 0.3)
        },
        brightnessBends: {
            TwoWayBend(startHue: 200.0 / 360, endHue: 300.0 / 360, target: 0.4)
        }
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
    let spectrum = Spectrum<HSB>(
        startSections: [BlackSection(), WhiteSection()],
        endSections: [BlackSection(), WhiteSection()]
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
    let spectrum = Spectrum<HSB>(
        startSections: [BlackSection()],
        endSections: [WhiteSection()]
    )

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: spectrum,
            axis: .horizontal
        )
        .colorSliderStyle(.automatic.thumbShape(Circle()))
        .colorSliderDimensions(thumbLength: 25)
    }
}

#Preview("Vertical HSB spectrum slider with circle thumb") {
    let spectrum = Spectrum<HSB>(
        startSections: [BlackSection()],
        endSections: [WhiteSection()]
    )

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: spectrum,
            axis: .vertical
        )
        .colorSliderStyle(.automatic.thumbShape(Circle()))
        .colorSliderDimensions(thumbLength: 25)
    }
}

#Preview("Horizontal HSB spectrum slider with Liquid Glass disabled") {
    let spectrum = Spectrum<HSB>()

    PreviewContainer { selection, progress in
        ColorSlider(
            value: progress,
            colorProvider: spectrum,
            axis: .horizontal
        )
        .colorSliderStyle(.automatic.liquidGlassThumb(.disabled))
    }
}

#Preview("HSB spectrum: Display P3 and sRGB") {
    let p3Spectrum = Spectrum<HSB>(gamut: .displayP3)
    let sRGBSpectrum = Spectrum<HSB>(gamut: .sRGB)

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
