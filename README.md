# Moonbeam

`Moonbeam` is a Swift package for color sliders with floating color previews.

## Requirements

- Swift 6.0
- iOS 18.0
- iPadOS 18.0
- macOS 15.0

## Dependencies

`Moonbeam` requires the following Swift framework:

- `SwiftUI`: For building color sliders and running animations

## Variations

`Moonbeam` supports three color slider modes—spectrum (HSB- and Oklch-based), gradient (color mixing-based) and hard-edge (discrete color blocks).

- **For spectrum sliders:** Use either the HSB or Oklch color space. To improve the legibility of certain colors, you can bend saturation and brightness (HSB) or lightness and chroma (Oklch) in specific sections using the `saturationBends`, `brightnessBends`, `lightnessBends` or `chromaBends` parameters. `Moonbeam` also supports starting or ending spectrum sliders with `.black` or `.white` monochrome sections via `startSections` and `endSections`.
- **For gradient sliders:** Create a precise gradient across two or more colors using the RGB, Oklab or Oklch color space.
- **For hard-edge sliders:** Create a slider with discrete color blocks by providing an explicit array of colors or adding the `.hardEdge(steps:)` modifier to an existing slider.

`Moonbeam` also offers gamut, layout and thumb style customization:

- **Color gamut:** Defaults to wide-gamut Display P3 (`.displayP3`). `.sRGB` is available as a `gamut` parameter.
- **Orientation:** Render sliders either horizontally or vertically.
- **Thumb styles:** Choose any shape, fill, shadow and stroke. Thumb shape defaults to `Capsule` for continuous sliders and `.colorOutline()` for hard-edge sliders.
- **Preview styles:** Choose any shape, shadow and stroke. Preview shape defaults to `RoundedRectangle`.

## Example (spectrum)

This example demonstrates how to create an HSB or Oklch spectrum slider using `Moonbeam`. Use `ColorSpectrum` to define the color space and hue range, add optional black or white `startSections` or `endSections`, and bend saturation, brightness, lightness or chroma using `saturationBends`, `brightnessBends`, `lightnessBends` or `chromaBends`.

HSB spectrum:

```swift
@State private var progress: Double = 0.5

private let spectrum = ColorSpectrum.hsb(
    startSections: [.black], // Fade from black
    endSections: [.white],   // Fade to white
    startHue: 0.0,
    endHue: 1.0,
    saturationBends: [
        .oneWay(startHue: 0.0, endHue: 40.0 / 360, target: 0.5)
    ]
)

var selectedColor: Color {
    spectrum.color(at: progress)
}

var body: some View {
    ColorSlider(
        value: $progress,
        provider: spectrum,
        axis: .horizontal
    )
    .colorSliderStyle(
        .automatic
            .thumbShape(Circle())
            .thumbFill(.white)
    )
}
```

Oklch spectrum:

```swift
@State private var progress: Double = 0.5

private let spectrum = ColorSpectrum.oklch(
    lightness: 0.75,
    chroma: 0.15,
    startHue: 0.0,
    endHue: 1.0,
    lightnessBends: [
        .oneWay(startHue: 0.0, endHue: 0.2, target: 0.9)
    ]
)

var body: some View {
    ColorSlider(
        value: $progress,
        provider: spectrum,
        axis: .horizontal
    )
}
```

## Example (gradient)

This example demonstrates how to create a gradient slider using `Moonbeam`. `Moonbeam` gradient sliders also support Oklch and Oklab color spaces.

```swift
@State private var progress: Double = 0.0

private let gradient = ColorGradient(colors: [.orange, .blue], colorSpace: .rgb)

var selectedColor: Color {
    gradient.color(at: progress)
}

var body: some View {
    ColorSlider(
        value: $progress,
        provider: gradient,
        axis: .vertical
    )
    .colorSliderStyle(.automatic.thumbShape(Circle()))
}
```

## Example (hard-edge)

This example demonstrates how to create a hard-edge slider. `Moonbeam` supports two types of hard-edge sliders—explicit and implicit. Explicit sliders use a custom array of `Color` objects. Implicit sliders convert a `ColorSpectrum` or `ColorGradient` into discrete color blocks.

### Explicit

Pass an array of colors to the `HardEdgeColors` data source:

```swift
@State private var progress: Double = 0.0

private let customStops = HardEdgeColors(colors: [
    .green, .yellow, .orange, .red, .purple, .blue
])

var selectedColor: Color {
    customStops.color(at: progress)
}

var body: some View {
    ColorSlider(
        value: $progress,
        provider: customStops,
        axis: .horizontal
    )
}
```

### Implicit

Add the `.hardEdge(steps:)` modifier to a gradient or spectrum provider to automatically sample discrete blocks:

```swift
@State private var progress: Double = 0.0

private let discreteGradient = ColorGradient(colors: [.red, .blue], colorSpace: .rgb)
    .hardEdge(steps: 6)

var selectedColor: Color {
    discreteGradient.color(at: progress)
}

var body: some View {
    ColorSlider(
        value: $progress,
        provider: discreteGradient,
        axis: .horizontal
    )
}
```

## Customization

`Moonbeam` uses an idiomatic SwiftUI styling architecture via the `ColorSliderStyle` protocol.

### Color gamut

`ColorSpectrum`, `ColorGradient` and `ColorSlider` initializers default to Display P3 (`.displayP3`). Constrain rendering to sRGB using the `.sRGB` `gamut` parameter.

```swift
private let spectrum = ColorSpectrum.oklch(
    lightness: 0.7,
    chroma: 0.3,
    gamut: .sRGB
)

var body: some View {
    ColorSlider(
        value: $progress,
        provider: spectrum
    )
}
```

### Callbacks

Pass `onEditingChanged` to any `ColorSlider` initializer to observe when a drag, tap, keyboard, or VoiceOver edit begins (`true`) and ends (`false`):

```swift
ColorSlider(
    value: $progress,
    provider: provider,
    onEditingChanged: { isEditing in
        if !isEditing {
            commitSelectedColor()
        }
    }
)
```

### Styling

Customize the appearance of any color slider by chaining modifiers onto `.automatic` inside `.colorSliderStyle(_:)`, or by initializing `DefaultColorSliderStyle` directly. Pass `nil` to `.trackShadow(_:)`, `.thumbShadow(_:)` or `.previewShadow(_:)` to remove a shadow.

```swift
ColorSlider(
    value: $progress,
    provider: provider
)
.colorSliderStyle(
    .automatic
        .trackShape(Rectangle())
        .trackStroke(.white, lineWidth: 1.0)
        .thumbShape(Circle())
        .thumbFill(.white)
        .thumbStroke(.white, lineWidth: 1.0)
        .thumbShadow(color: .black, radius: 5)
        .glassThumb(.never)
        .previewShape(RoundedRectangle(cornerRadius: 8))
        .previewStroke(.white, lineWidth: 1.0)
        .previewShadow(nil)
)
```

To build a custom layout, create a struct that conforms to the `ColorSliderStyle` protocol.

### Custom preview

Pass a trailing `preview` closure to any `ColorSlider` initializer to replace `ColorSliderPreview`. The closure receives the slider's environment-resolved `Color` and is automatically sized to `ColorSliderDimensions.previewSize`.

For a split before/after comparison swatch:

```swift
let originalColor: Color

var body: some View {
    ColorSlider(
        value: $progress,
        provider: provider
    ) { currentColor in
        HStack(spacing: 0) {
            originalColor
            currentColor
        }
    }
}
```

To hide the floating color preview, apply `.colorSliderPreviewVisibility(.hidden)`:

```swift
ColorSlider(
    value: $progress,
    provider: provider
)
.colorSliderPreviewVisibility(.hidden)
```

### Thumbless sliders

Apply `.colorSliderThumbVisibility(.hidden)` for a track where touching down at a color on the track opens the floating color preview:

```swift
ColorSlider(
    value: $progress,
    provider: provider,
    axis: .vertical
)
.colorSliderThumbVisibility(.hidden)
.colorSliderTrackDimensions(length: 260, thickness: 12)
```

### Environment modifiers

Apply these SwiftUI environment modifiers to a single `ColorSlider` or its parent view:

- `.colorSliderTrackDimensions(length:thickness:cornerRadius:)`
- `.colorSliderThumbDimensions(thickness:length:)`
- `.colorSliderThumbDragScale(_:)`
- `.colorSliderThumbStyle(_:)` *(defaults to `.colorOutline()` for hard-edge sliders, otherwise `.standard`)*
- `.colorSliderThumbVisibility(_:)`
- `.colorSliderSnapsToColor(_:)` *(defaults to `true` for `.colorOutline` hard-edge sliders)*
- `.colorSliderAllowsRubberBanding(_:)` *(defaults to `true` for visible `.colorOutline` hard-edge sliders, otherwise `false`)*
- `.colorSliderAllowsTapToSeek(_:)` *(defaults to `true` for hard-edge sliders, otherwise `false`)*
- `.colorSliderAllowsTrackScrubbing(_:)` *(defaults to `true` when thumb visibility is `.hidden`, otherwise `false`)*
- `.colorSliderPreviewSize(_:)`
- `.colorSliderPreviewHiddenScale(_:)`
- `.colorSliderPreviewPosition(_:spacing:)`
- `.colorSliderPreviewVisibility(_:)`
- `.colorSliderDragMinimumDistance(_:)`
- `.colorSliderAccessibilityStep(_:)`
- `.colorSliderAccessibilityPositionVisibility(_:)`
- `.colorSliderAccessibilityValueFormatter(_:)`

## Accessibility

Moonbeam features built-in VoiceOver support. Sliders announce their current position (percentage for continuous sliders; one-based index for hard-edge sliders) and, for spectrum providers, a descriptive color name (e.g., `"dark blue, 45%"`; `"orange, 2 of 6"`).

Replace the default `"Color Slider"` label with SwiftUI's `.accessibilityLabel(_:)`, adjust the VoiceOver increment with `.colorSliderAccessibilityStep(_:)`, hide positions with `.colorSliderAccessibilityPositionVisibility(.hidden)` or supply custom descriptions with `.colorSliderAccessibilityValueFormatter(_:)`.

### Localization

By default, localization keys resolve from the host app's main bundle. Define any of the following custom localization keys:

- **Default label:** `"moonbeam.accessibility.label"` (defaults to `"Color Slider"`)
- **Colors:** `"moonbeam.color.black"`, `"moonbeam.color.white"`, `"moonbeam.color.gray"`, `"moonbeam.color.red"`, `"moonbeam.color.orange"`, `"moonbeam.color.yellow"`, `"moonbeam.color.green"`, `"moonbeam.color.cyan"`, `"moonbeam.color.blue"`, `"moonbeam.color.purple"`, `"moonbeam.color.pink"`
- **Tone modifiers:** `"moonbeam.tone.light"`, `"moonbeam.tone.dark"`, `"moonbeam.tone.bright"`, `"moonbeam.tone.dull"`
- **Format strings:**
  - `"moonbeam.format.color_name"` (defaults to `"%1$@ %2$@"`, combining tone modifier and base color)
  - `"moonbeam.format.slider_value"` (defaults to `"%1$@, %2$@"`, combining color name and position)
  - `"moonbeam.format.slider_position"` (defaults to `"%1$lld of %2$lld"`, for discrete hard-edge slider positions)

## Structure

<details>
<summary>(Click to expand)</summary>

```
Moonbeam/
└── Sources/
  ├── Moonbeam/
  │ ├── Environment/
  │ │ ├── ColorSliderDefaults.swift: Global default metrics and constants
  │ │ ├── ColorSliderDimensions.swift: Layout and geometry dimensions for sliders
  │ │ ├── ColorSliderViewModifiers.swift: View modifiers for layout, animation and accessibility
  │ │ └── MoonbeamTelemetry.swift: Lightweight wrapper for telemetry and non-fatal production logging
  │ ├── Providers/
  │ │ ├── Gradient/
  │ │ │ └── ColorGradient.swift: Data source model for linear color gradient calculations
  │ │ ├── HardEdge/
  │ │ │ └── HardEdgeColors.swift: Data source model for sliders with discrete color blocks
  │ │ ├── Spectrum/
  │ │ │ ├── Sections/
  │ │ │ │ ├── BendSection.swift: Bend section definitions
  │ │ │ │ └── MonochromeSection.swift: Black and white section definitions
  │ │ │ ├── ColorSpectrum.swift: Dynamic generator for spectrum colors
  │ │ │ ├── SpectrumCore.swift: Utilities and Metal encoders for spectrums
  │ │ │ ├── SpectrumGenerator.swift: Pure-Swift evaluation logic for spectrums
  │ │ │ └── SpectrumNameResolver.swift: Mapping utility that returns color names based on hue and intensity values
  │ │ ├── ColorSliderProvider.swift: Protocol and enums defining color providers, track rendering and gamuts
  │ │ └── ColorSpaceConverter.swift: Mathematical conversions between Oklch, Oklab and RGB
  │ ├── Shaders/
  │ │ └── ColorSliderShaders.metal: Metal shaders for hardware-accelerated gradient and spectrum rendering
  │ ├── State/
  │ │ ├── ColorSliderLayout.swift: Layout mathematics and state normalization
  │ │ └── ColorSliderState.swift: State manager for drag gestures
  │ ├── Styles/
  │ │ ├── ColorSliderStyle.swift: Core protocol and type-erased wrapper for styling
  │ │ ├── ColorSliderStyleConfiguration.swift: Exposes styles to slider state and internal views
  │ │ ├── DefaultColorSliderStyle.swift: Customizable ZStack layout
  │ │ └── DefaultColorSliderStyle+Modifiers.swift: Shadow and stroke definitions for the default slider style
  │ └── Views/
  │   ├── Components/
  │   │ ├── ColorSliderPreview.swift: Floating color preview of the currently selected color
  │   │ ├── ThumbView.swift: Draggable thumb view
  │   │ └── TrackView.swift: Slider track view
  │   ├── Previews/
  │   │ ├── GradientSliders.swift: Previews for gradient sliders
  │   │ ├── HardEdgeSliders.swift: Previews for hard-edge block sliders
  │   │ ├── HSBSliders.swift: Previews for HSB sliders
  │   │ ├── OklchSliders.swift: Previews for Oklch sliders
  │   │ └── PreviewContainer.swift: Helper container view for standardized previews
  │   ├── ColorSlider.swift: Main color slider view
  │   └── ColorSlider+Initializers.swift: Color slider convenience initializers
  └── MoonbeamShared/
    ├── include/
    │ ├── MoonbeamShared.h: Shared C/Metal headers and data structures
    │ └── module.modulemap: Clang module map for bridging MoonbeamShared
    └── MoonbeamShared.c: Blank C file to satisfy Swift Package Manager (SPM) requirements
```
</details>

## Usage

Follow these steps to integrate `Moonbeam` into your project:

1. **Install Xcode:** Ensure you are running Xcode 16 or later to support Swift 6.0, iOS 18 and macOS 15.

2. **Install the package:** Add `Moonbeam` to your `Package.swift` dependencies:

    ```swift
    dependencies: [
        .package(url: "https://github.com/adamggrim/Moonbeam.git", from: "1.0.0")
    ]
    ```

3. Use the package in your project:

    ```swift
    import Moonbeam
    ```

## License

This project is licensed under the MIT License.

## Contributors

- Adam Grim (@adamggrim)
