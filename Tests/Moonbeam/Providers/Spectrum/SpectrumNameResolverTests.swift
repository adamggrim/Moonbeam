import Testing
@testable import Moonbeam
import Foundation

@Suite struct SpectrumNameResolverTests {
    let strings: ColorSpectrum.AccessibilityStrings = {
        var strings = ColorSpectrum.AccessibilityStrings()
        strings.gray = "Grau, teurer Freund, ist alle Theorie"
        strings.black = "No light; but rather darkness visible"
        strings.white = "Hail holy light, offspring of Heaven first-born"
        strings.red = "ἦμος δ᾿ ἠριγένεια φάνη ῥοδοδάκτυλος Ἠώς"
        strings.cyan = "ψάμμῳ κυανέη· τοὺς δὲ χλωρὸν δέος ᾕρει"
        strings.format = "%1$@ %2$@"
        strings.dark = "Thou who didst waken from his summer dreams"
        strings.blue = "The blue Mediterranean, where he lay"
        strings.light = "Tasting of Flora"
        strings.green = "and the country green"
        return strings
    }()

    @Test("Resolve pure gray in HSB")
    func hsbGray() {
        // Gray threshold: primary < 0.05
        let name = SpectrumNameResolver.name(
            hue: 0.0, primary: 0.0, secondary: 0.5, colorSpace: .hsb, strings: strings
        )
        #expect(name == strings.gray)
    }

    @Test("Resolve black and white boundaries")
    func blackAndWhite() {
        let black = SpectrumNameResolver.name(
            hue: 0.0, primary: 0.0, secondary: 0.1, colorSpace: .hsb, strings: strings
        )
        #expect(black == strings.black)

        let white = SpectrumNameResolver.name(
            hue: 0.0, primary: 0.0, secondary: 0.9, colorSpace: .hsb, strings: strings
        )
        #expect(white == strings.white)
    }

    @Test("Resolve base hue names in HSB and Oklch")
    func baseHues() {
        let hsbRed = SpectrumNameResolver.name(
            hue: 0.0, primary: 0.6, secondary: 0.6, colorSpace: .hsb, strings: strings
        )
        #expect(hsbRed == strings.red)

        let hsbCyan = SpectrumNameResolver.name(
            hue: 0.5, primary: 0.6, secondary: 0.6, colorSpace: .hsb, strings: strings
        )
        #expect(hsbCyan == strings.cyan)

        // Pure sRGB red in Oklch sits at ~29.2° (hue ≈ 0.081).
        let oklchRed = SpectrumNameResolver.name(
            hue: 29.2 / 360.0, primary: 0.14, secondary: 0.63, colorSpace: .oklch, strings: strings
        )
        #expect(oklchRed == strings.red)

        // Pure sRGB cyan in Oklch sits at ~194.8° (hue ≈ 0.541).
        let oklchCyan = SpectrumNameResolver.name(
            hue: 194.8 / 360.0, primary: 0.14, secondary: 0.75, colorSpace: .oklch, strings: strings
        )
        #expect(oklchCyan == strings.cyan)
    }

    @Test("Resolve tone modifiers")
    func toneModifiers() {
        // HSB dark boundary: secondary < 0.3
        let darkBlue = SpectrumNameResolver.name(
            hue: 0.65, primary: 0.6, secondary: 0.2, colorSpace: .hsb, strings: strings
        )
        #expect(darkBlue == String(format: strings.format, strings.dark!, strings.blue))

        // Oklch light boundary: secondary > 0.8 && primary < 0.1
        let lightGreen = SpectrumNameResolver.name(
            hue: 0.35, primary: 0.05, secondary: 0.9, colorSpace: .oklch, strings: strings
        )
        #expect(lightGreen == String(format: strings.format, strings.light!, strings.green))
    }

    @Test("Resolve accessibility names using stored configuration and default strings")
    func spectrumAccessibilityColorNameResolution() {
        let spectrum = ColorSpectrum.hsb(
            startSections: [.black(fraction: 0.2)],
            endSections: [.white(fraction: 0.2)],
            startHue: 0.0,
            endHue: 1.0,
            saturation: 0.6,
            brightness: 1.0
        )

        #expect(spectrum.accessibilityColorName(at: 0.0) == ColorSpectrum.AccessibilityStrings.default.black)
        #expect(spectrum.accessibilityColorName(at: 0.2) == ColorSpectrum.AccessibilityStrings.default.red)
        #expect(spectrum.accessibilityColorName(at: 0.5) == ColorSpectrum.AccessibilityStrings.default.cyan)
        #expect(spectrum.accessibilityColorName(at: 1.0) == ColorSpectrum.AccessibilityStrings.default.white)
    }

    @Test("ColorSpectrum uses custom accessibility strings when provided")
    func spectrumCustomAccessibilityStrings() {
        let spectrum = ColorSpectrum.hsb(
            startSections: [.black(fraction: 0.2)],
            endSections: [.white(fraction: 0.2)],
            startHue: 0.0,
            endHue: 1.0,
            saturation: 0.6,
            brightness: 1.0,
            accessibilityStrings: strings
        )

        #expect(spectrum.accessibilityColorName(at: 0.0) == strings.black)
        #expect(spectrum.accessibilityColorName(at: 0.2) == strings.red)
        #expect(spectrum.accessibilityColorName(at: 0.5) == strings.cyan)
        #expect(spectrum.accessibilityColorName(at: 1.0) == strings.white)
    }

    @Test("Default accessibility strings fall back to human-readable English labels")
    func defaultAccessibilityStringFallbacks() {
        let defaults = ColorSpectrum.AccessibilityStrings()

        #expect(defaults.black == "black")
        #expect(defaults.white == "white")
        #expect(defaults.gray == "gray")
        #expect(defaults.red == "red")
        #expect(defaults.orange == "orange")
        #expect(defaults.yellow == "yellow")
        #expect(defaults.green == "green")
        #expect(defaults.cyan == "cyan")
        #expect(defaults.blue == "blue")
        #expect(defaults.purple == "purple")
        #expect(defaults.pink == "pink")
        #expect(defaults.light == "light")
        #expect(defaults.dark == "dark")
        #expect(defaults.bright == "bright")
        #expect(defaults.dull == "dull")
        #expect(defaults.format == "%1$@ %2$@")
    }

    @Test("Bundled string catalog in Bundle.module defines every accessibility key")
    func bundledStringCatalogContainsAllKeys() {
        let keys = [
            "moonbeam.accessibility.label",
            "moonbeam.color.black",
            "moonbeam.color.white",
            "moonbeam.color.gray",
            "moonbeam.color.red",
            "moonbeam.color.orange",
            "moonbeam.color.yellow",
            "moonbeam.color.green",
            "moonbeam.color.cyan",
            "moonbeam.color.blue",
            "moonbeam.color.purple",
            "moonbeam.color.pink",
            "moonbeam.tone.light",
            "moonbeam.tone.dark",
            "moonbeam.tone.bright",
            "moonbeam.tone.dull",
            "moonbeam.format.color_name",
            "moonbeam.format.slider_position",
            "moonbeam.format.slider_value"
        ]

        for key in keys {
            let resolved = ColorSpectrum.AccessibilityStrings.localized(key, bundle: .module)
            #expect(resolved != key)
            #expect(!resolved.isEmpty)
        }

        let missingKey = "moonbeam.unknown.key"
        #expect(ColorSpectrum.AccessibilityStrings.localized(missingKey, bundle: .module) == missingKey)
    }
}
