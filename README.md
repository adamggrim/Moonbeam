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

- **For spectrum sliders:** Use either the HSB or Oklch color space. To improve the legibility of certain colors, you can bend saturation and brightness (HSB) or lightness and chroma (Oklch) in specific sections using the `saturationBends`, `brightnessBends`, `lightnessBends` or `chromaBends` parameters. `Moonbeam` also supports starting or ending spectrum sliders with `BlackSection` or `WhiteSection` via `startSections` and `endSections`.
- **For gradient sliders:** Create a precise gradient across two or more colors using the RGB, Oklab or Oklch color space.
- **For hard-edge sliders:** Create a slider with discrete color blocks by providing an explicit array of colors or adding the `.hardEdge(into:)` modifier to an existing slider.

`Moonbeam` also offers gamut, layout and thumb style customization:

- **Color gamut:** Defaults to wide-gamut Display P3 (`.displayP3`). `.sRGB` is available as a `gamut` parameter.
- **Orientation:** Render sliders either horizontally or vertically.
- **Thumb styles:** Choose any shape, fill, shadow and stroke. Thumb shape defaults to `Capsule` for continuous sliders and `.colorOutline()` for hard-edge sliders.
- **Preview styles:** Choose any shape, shadow and stroke. Preview shape defaults to `RoundedRectangle`.

## Example (spectrum)

This example demonstrates how to create an HSB spectrum slider using `Moonbeam`.

1. **Initialize the state variable**
    ```swift
    @State private var progress: Double = 0.5
    ```

2. **Create the slider and add modifiers:**

    Use the `Spectrum` data source to define the color space and hue range. Add optional black or white `startSections` or `endSections`. Bend saturation, brightness, lightness or chroma using the `saturationBends`, `brightnessBends`, `lightnessBends` or `chromaBends` parameters.

    HSB spectrum:

    ```swift
    let spectrum = Spectrum<HSB>(
        startSections: [BlackSection()], // Fade from black
        endSections: [WhiteSection()],   // Fade to white
        startHue: 0.0,
        endHue: 1.0,
        saturationBends: {
            OneWayBend(startHue: 0.0, endHue: 40.0 / 360, target: 0.5)
        }
    )

    let selectedColor = spectrum.color(at: progress)

    ColorSlider(
        value: $progress,
        colorProvider: spectrum,
        axis: .horizontal
    )
    .colorSliderStyle(
        .automatic
            .thumbShape(Circle())
            .thumbFill(.white)
    )
    ```

    Oklch spectrum:

    ```swift
    ColorSlider(
        value: $progress,
        colorProvider: Spectrum<Oklch>(
            lightness: 0.75,
            chroma: 0.15,
            startHue: 0.0,
            endHue: 1.0,
            lightnessBends: {
                OneWayBend(startHue: 0.0, endHue: 0.2, target: 0.9)
            }
        ),
        axis: .horizontal
    )
    ```

## Example (gradient)

This example demonstrates how to create a gradient slider using `Moonbeam`.

1. **Initialize the state variable**

```swift
@State private var progress: Double = 0.0
```

2. **Create the slider and add modifiers**

    `Moonbeam` gradient sliders also support Oklch and Oklab color spaces.

    ```swift
    let gradient = ColorGradient(colors: [.orange, .blue], colorSpace: .rgb)
    let selectedColor = gradient.color(at: progress)

    ColorSlider(
        value: $progress,
        colorProvider: gradient,
        axis: .vertical
    )
    .colorSliderStyle(.automatic.thumbShape(Circle()))
    ```

## Example (hard-edge)

This example demonstrates how to create a hard-edge slider. `Moonbeam` supports two types of hard-edge sliders—explicit and implicit. Explicit sliders use a custom array of `Color` objects. Implicit sliders convert a `Spectrum` or `ColorGradient` into discrete color blocks.

### Explicit

1. **Create the data source**

    ```swift
    let customStops = HardEdgeColors(colors: [
        .green, .yellow, .orange, .red, .purple, .blue
    ])
    ```

2. **Create the slider**

    Pass an array of colors to the `HardEdgeColors` data source.

    ```swift
    @State private var progress: Double = 0.0

    var selectedColor: Color {
        customStops.color(at: progress)
    }

    var body: some View {
        ColorSlider(
            value: $progress,
            colorProvider: customStops,
            axis: .horizontal
        )
    }
    ```

### Implicit

1. **Initialize the state variable**

    ```swift
    @State private var progress: Double = 0.0
    ```

2. **Create the slider and add modifiers**

    Add the `.hardEdge(into:)` modifier to a gradient or spectrum slider to automatically sample the track.

    ```swift
    let discreteGradient = ColorGradient(colors: [.red, .blue], colorSpace: .rgb)
        .hardEdge(into: 6)
    let selectedColor = discreteGradient.color(at: progress)

    ColorSlider(
        value: $progress,
        colorProvider: discreteGradient,
        axis: .horizontal
    )
    ```

## Customization

`Moonbeam` uses an idiomatic SwiftUI styling architecture via the `ColorSliderStyle` protocol.

### Color gamut

`Spectrum`, `ColorGradient` and `ColorSlider` initializers default to Display P3 (`.displayP3`). Constrain rendering to sRGB using the `.sRGB` `gamut` parameter.

```swift
ColorSlider(
    value: $progress,
    colorProvider: Spectrum<Oklch>(
        lightness: 0.7,
        chroma: 0.3,
        gamut: .sRGB
    )
)
```

### Callbacks

Pass `onEditingChanged` to any `ColorSlider` initializer to observe when a drag, tap, keyboard, or VoiceOver edit begins (`true`) and ends (`false`):

```swift
ColorSlider(
    value: $progress,
    colorProvider: colorProvider,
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
    colorProvider: colorProvider
)
.colorSliderStyle(
    .automatic
        .trackShape(Rectangle())
        .trackStroke(.white, lineWidth: 1.0)
        .thumbShape(Circle())
        .thumbFill(.white)
        .thumbStroke(.white, lineWidth: 1.0)
        .thumbShadow(ShapeShadow(color: .black, radius: 5))
        .liquidGlassThumb(.disabled)
        .previewShape(RoundedRectangle(cornerRadius: 8))
        .previewStroke(.white, lineWidth: 1.0)
        .previewShadow(nil)
)
```

To build a custom layout, create a struct that conforms to the `ColorSliderStyle` protocol.

### Custom preview

Pass a trailing `preview` closure to any `ColorSlider` initializer to replace `ColorPreviewView`.

For a split before/after comparison swatch:

```swift
@Environment(\.controlSize) private var controlSize
let originalColor: Color

var body: some View {
    let previewSize = ColorSliderDefaults.previewSize(for: controlSize)

    ColorSlider(
        value: $progress,
        colorProvider: colorProvider
    ) { currentColor in
        HStack(spacing: 0) {
            originalColor
            currentColor
        }
        .frame(width: previewSize, height: previewSize)
    }
}
```

To hide the floating color preview, pass `preview: nil`:

```swift
ColorSlider(
    value: $progress,
    colorProvider: colorProvider,
    preview: nil
)
```

### Environment modifiers

Apply these SwiftUI environment modifiers to a single `ColorSlider` or its parent view:

- `.colorSliderDimensions(length:thickness:cornerRadius:thumbThickness:thumbLength:previewSize:previewHiddenScale:thumbDragScale:)`
- `.colorSliderThumbStyle(_:)` *(defaults to `.colorOutline()` for hard-edge sliders, otherwise `.standard`)*
- `.colorSliderSnapsToColor(_:)` *(defaults to `true` for `.colorOutline` hard-edge sliders)*
- `.colorSliderRubberBanding(_:)` *(defaults to `true` for `.colorOutline` hard-edge sliders, otherwise `false`)*
- `.colorSliderTapToSeek(_:)` *(defaults to `true` for hard-edge sliders, otherwise `false`)*
- `.colorSliderPreviewPosition(_:spacing:)`
- `.colorSliderDragMinimumDistance(_:)`
- `.colorSliderAccessibilityStep(_:)`
- `.colorSliderAccessibilityPercentageHidden(_:)`
- `.colorSliderAccessibilityFormatter(_:)`

## Accessibility

Moonbeam features built-in VoiceOver and keyboard support. Sliders announce their current percentage and (for `Spectrum` providers) a descriptive color name (e.g., `"dark blue, 45%"`).

Adjust the VoiceOver increment with `.colorSliderAccessibilityStep(_:)`, hide percentages with `.colorSliderAccessibilityPercentageHidden(_:)` or supply custom descriptions with `.colorSliderAccessibilityFormatter(_:)`.

### Localization

By default, localization keys resolve from the host app's main bundle. Define any of the following custom localization keys:

- **Colors:** `"black"`, `"white"`, `"gray"`, `"red"`, `"orange"`, `"yellow"`, `"green"`, `"cyan"`, `"blue"`, `"purple"`, `"pink"`
- **Tone modifiers:** `"light"`, `"dark"`, `"bright"`, `"dull"`
- **Format strings:**
  - `"color_name_format"` (defaults to `"%1$@ %2$@"`, combining tone modifier and base color)
  - `"continuous_slider_value_format"` (defaults to `"%1$@, %2$@"`, combining color name and percentage)
  - `"hard_edge_slider_position_format"` (defaults to `"%1$lld of %2$lld"`)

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
  │ │ ├── ShapeModifiers.swift: Shadow and stroke modifiers for component shapes
  │ │ └── Telemetry.swift: Lightweight wrapper for telemetry and non-fatal production logging
  │ ├── Providers/
  │ │ ├── Gradient/
  │ │ │ └── ColorGradient.swift: Data source model for linear color gradient calculations
  │ │ ├── HardEdge/
  │ │ │ └── HardEdgeColors.swift: Data source model for sliders with discrete color blocks
  │ │ ├── Spectrum/
  │ │ │ ├── Sections/
  │ │ │ │ ├── BendSection.swift: Bend section definitions
  │ │ │ │ └── MonochromeSection.swift: Black and white section definitions
  │ │ │ ├── SpectrumColorSpace.swift: Dynamic generator for spectrum colors
  │ │ │ ├── SpectrumCore.swift: Utilities and Metal encoders for spectrums
  │ │ │ ├── SpectrumGenerator.swift: Pure-Swift fallback logic for spectrums
  │ │ │ └── SpectrumNameResolver.swift: Mapping utility that returns color names based on hue and intensity values
  │ │ ├── ColorProvider.swift: Protocols and enums defining data sources and rendering methods
  │ │ └── ColorSpaceConverter.swift: Mathematical conversions between Oklch, Oklab and RGB
  │ ├── Shaders/
  │ │ └── ColorSliderShaders.metal: Metal shaders for hardware-accelerated gradient and spectrum rendering
  │ ├── State/
  │ │ ├── ColorSliderLayout.swift: Layout mathematics and state normalization
  │ │ └── ColorSliderState.swift: State manager for drag gestures
  │ ├── Styles/
  │ │ ├── ColorSliderStyle.swift: Core protocol and type-erased wrapper for styling
  │ │ ├── ColorSliderStyleConfiguration.swift: Exposes styles to slider state and internal views
  │ │ └── DefaultColorSliderStyle.swift: Customizable ZStack layout implementation
  │ └── Views/
  │   ├── Components/
  │   │ ├── ColorPreviewView.swift: Floating color preview of the currently selected color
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
