import SwiftUI

public extension ColorSlider where Preview == ColorSliderPreview {
    /// Initializes a customizable color slider with the default floating color
    /// preview.
    ///
    /// - Parameters:
    ///   - value: A binding to the slider's value within `bounds`.
    ///   - bounds: The range of valid values. Defaults to `0...1`.
    ///   - selection: An optional binding that receives the slider's resolved
    ///     color whenever the value or environment changes.
    ///   - colorProvider: The source defining the color calculations and
    ///     rendering.
    ///   - label: A localized string key used for VoiceOver accessibility.
    ///     Defaults to "Color Slider".
    ///   - axis: The layout orientation of the slider (`.horizontal` or
    ///     `.vertical`). Defaults to `.horizontal`.
    ///   - onEditingChanged: A callback for when editing begins and ends.
    init<V: BinaryFloatingPoint & Sendable>(
        value: Binding<V>,
        in bounds: ClosedRange<V> = 0...1,
        selection: Binding<Color>? = nil,
        colorProvider: Source,
        label: LocalizedStringKey = "Color Slider",
        axis: Axis = .horizontal,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) {
        self.init(
            value: Self.normalizedBinding(for: value, in: bounds),
            selection: selection,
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
    ///   - value: A binding to the slider's value within `bounds`.
    ///   - bounds: The range of valid values. Defaults to `0...1`.
    ///   - selection: An optional binding that receives the slider's resolved
    ///     color whenever the value or environment changes.
    ///   - label: A localized string key used for VoiceOver accessibility.
    ///     Defaults to "Color Slider".
    ///   - axis: The layout orientation of the slider (`.horizontal` or
    ///     `.vertical`). Defaults to `.horizontal`.
    ///   - gamut: The target RGB color gamut. Defaults to `.displayP3`.
    ///   - onEditingChanged: A callback for when editing begins and ends.
    ///   - preview: A view builder that receives the slider's resolved current
    ///     color and creates a custom floating color preview.
    init<V: BinaryFloatingPoint & Sendable>(
        value: Binding<V>,
        in bounds: ClosedRange<V> = 0...1,
        selection: Binding<Color>? = nil,
        label: LocalizedStringKey = "Color Slider",
        axis: Axis = .horizontal,
        gamut: ColorSliderGamut = .displayP3,
        onEditingChanged: @escaping (Bool) -> Void = { _ in },
        @ViewBuilder preview: @escaping @MainActor (Color) -> Preview
    ) {
        self.init(
            value: Self.normalizedBinding(for: value, in: bounds),
            selection: selection,
            colorProvider: ColorSpectrum.hsb(gamut: gamut),
            label: label,
            axis: axis,
            onEditingChanged: onEditingChanged,
            previewBuilder: preview
        )
    }
}

public extension ColorSlider where Source == ColorSpectrum, Preview == ColorSliderPreview {
    /// Initializes a customizable color slider with a default HSB spectrum.
    ///
    /// - Parameters:
    ///   - value: A binding to the slider's value within `bounds`.
    ///   - bounds: The range of valid values. Defaults to `0...1`.
    ///   - selection: An optional binding that receives the slider's resolved
    ///     color whenever the value or environment changes.
    ///   - label: A localized string key used for VoiceOver accessibility.
    ///     Defaults to "Color Slider".
    ///   - axis: The layout orientation of the slider (`.horizontal` or
    ///     `.vertical`). Defaults to `.horizontal`.
    ///   - gamut: The target RGB color gamut. Defaults to `.displayP3`.
    ///   - onEditingChanged: A callback for when editing begins and ends.
    init<V: BinaryFloatingPoint & Sendable>(
        value: Binding<V>,
        in bounds: ClosedRange<V> = 0...1,
        selection: Binding<Color>? = nil,
        label: LocalizedStringKey = "Color Slider",
        axis: Axis = .horizontal,
        gamut: ColorSliderGamut = .displayP3,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) {
        self.init(
            value: Self.normalizedBinding(for: value, in: bounds),
            selection: selection,
            colorProvider: ColorSpectrum.hsb(gamut: gamut),
            label: label,
            axis: axis,
            onEditingChanged: onEditingChanged,
            previewBuilder: nil
        )
    }
}
