import SwiftUI

public extension ColorSlider where Preview == ColorSliderPreview {
    /// Initializes a customizable color slider with the default floating color
    /// preview.
    ///
    /// - Parameters:
    ///   - value: A binding to the slider's normalized position (0.0 to 1.0).
    ///   - colorProvider: The source defining the color calculations and
    ///     rendering.
    ///   - label: A localized string key used for VoiceOver accessibility.
    ///     Defaults to "Color Slider".
    ///   - axis: The layout orientation of the slider (`.horizontal` or
    ///     `.vertical`). Defaults to `.horizontal`.
    ///   - onEditingChanged: A callback for when editing begins and ends.
    init(
        value: Binding<Double>,
        colorProvider: Source,
        label: LocalizedStringKey = "Color Slider",
        axis: Axis = .horizontal,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) {
        self.init(
            value: value,
            colorProvider: colorProvider,
            label: label,
            axis: axis,
            onEditingChanged: onEditingChanged,
            previewBuilder: nil
        )
    }
}

public extension ColorSlider where Preview == EmptyView {
    /// Initializes a customizable color slider without a floating color preview.
    ///
    /// - Parameters:
    ///   - value: A binding to the slider's normalized position (0.0 to 1.0).
    ///   - colorProvider: The source defining the color calculations and
    ///     rendering.
    ///   - label: A localized string key used for VoiceOver accessibility.
    ///     Defaults to "Color Slider".
    ///   - axis: The layout orientation of the slider (`.horizontal` or
    ///     `.vertical`). Defaults to `.horizontal`.
    ///   - preview: Explicitly pass `nil` or `EmptyView()` to hide the preview.
    ///   - onEditingChanged: A callback for when editing begins and ends.
    init(
        value: Binding<Double>,
        colorProvider: Source,
        label: LocalizedStringKey = "Color Slider",
        axis: Axis = .horizontal,
        preview: Preview?,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) {
        self.init(
            value: value,
            colorProvider: colorProvider,
            label: label,
            axis: axis,
            onEditingChanged: onEditingChanged,
            previewBuilder: nil
        )
    }
}

public extension ColorSlider where Source == ColorSpectrum {
    /// Initializes a customizable color slider with a default HSB spectrum and
    /// custom preview view.
    ///
    /// - Parameters:
    ///   - value: A binding to the slider's normalized position (0.0 to 1.0).
    ///   - label: A localized string key used for VoiceOver accessibility.
    ///     Defaults to "Color Slider".
    ///   - axis: The layout orientation of the slider (`.horizontal` or
    ///     `.vertical`). Defaults to `.horizontal`.
    ///   - gamut: The target RGB color gamut. Defaults to `.displayP3`.
    ///   - onEditingChanged: A callback for when editing begins and ends.
    ///   - preview: A view builder that receives the slider's resolved current
    ///     color and creates a custom floating color preview.
    init(
        value: Binding<Double>,
        label: LocalizedStringKey = "Color Slider",
        axis: Axis = .horizontal,
        gamut: ColorSliderGamut = .displayP3,
        onEditingChanged: @escaping (Bool) -> Void = { _ in },
        @ViewBuilder preview: @escaping @MainActor (Color) -> Preview
    ) {
        self.init(
            value: value,
            colorProvider: ColorSpectrum.hsb(gamut: gamut),
            label: label,
            axis: axis,
            onEditingChanged: onEditingChanged,
            preview: preview
        )
    }
}

public extension ColorSlider where Source == ColorSpectrum, Preview == ColorSliderPreview {
    /// Initializes a customizable color slider with a default HSB spectrum.
    ///
    /// - Parameters:
    ///   - value: A binding to the slider's normalized position (0.0 to 1.0).
    ///   - label: A localized string key used for VoiceOver accessibility.
    ///     Defaults to "Color Slider".
    ///   - axis: The layout orientation of the slider (`.horizontal` or
    ///     `.vertical`). Defaults to `.horizontal`.
    ///   - gamut: The target RGB color gamut. Defaults to `.displayP3`.
    ///   - onEditingChanged: A callback for when editing begins and ends.
    init(
        value: Binding<Double>,
        label: LocalizedStringKey = "Color Slider",
        axis: Axis = .horizontal,
        gamut: ColorSliderGamut = .displayP3,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) {
        self.init(
            value: value,
            colorProvider: ColorSpectrum.hsb(gamut: gamut),
            label: label,
            axis: axis,
            onEditingChanged: onEditingChanged,
            previewBuilder: nil
        )
    }
}

public extension ColorSlider where Source == ColorSpectrum, Preview == EmptyView {
    /// Initializes a customizable color slider with a default HSB spectrum and
    /// no floating color preview.
    ///
    /// - Parameters:
    ///   - value: A binding to the slider's normalized position (0.0 to 1.0).
    ///   - label: A localized string key used for VoiceOver accessibility.
    ///     Defaults to "Color Slider".
    ///   - axis: The layout orientation of the slider (`.horizontal` or
    ///     `.vertical`). Defaults to `.horizontal`.
    ///   - gamut: The target RGB color gamut. Defaults to `.displayP3`.
    ///   - preview: Explicitly pass `nil` or `EmptyView()` to hide the preview.
    ///   - onEditingChanged: A callback for when editing begins and ends.
    init(
        value: Binding<Double>,
        label: LocalizedStringKey = "Color Slider",
        axis: Axis = .horizontal,
        gamut: ColorSliderGamut = .displayP3,
        preview: Preview?,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) {
        self.init(
            value: value,
            colorProvider: ColorSpectrum.hsb(gamut: gamut),
            label: label,
            axis: axis,
            onEditingChanged: onEditingChanged,
            previewBuilder: nil
        )
    }
}
