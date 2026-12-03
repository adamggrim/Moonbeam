import SwiftUI

/// A type that applies a custom appearance to a color slider.
public protocol ColorSliderStyle: DynamicProperty, Sendable {
    /// A view that represents the body of a color slider.
    associatedtype Body: View

    /// Creates a view that represents the body of a color slider.
    ///
    /// - Parameter configuration: The properties and subviews of the color
    ///   slider.
    /// - Returns: A fully assembled layout view.
    @MainActor @ViewBuilder func makeBody(configuration: Configuration) -> Body

    /// An alias for the configuration properties provided to the style.
    typealias Configuration = ColorSliderStyleConfiguration
}

// MARK: - Environment

private struct ColorSliderStyleKey: EnvironmentKey {
    static let defaultValue: any ColorSliderStyle = DefaultColorSliderStyle()
}

extension EnvironmentValues {
    /// The active color slider style applied to the view hierarchy.
    var colorSliderStyle: any ColorSliderStyle {
        get { self[ColorSliderStyleKey.self] }
        set { self[ColorSliderStyleKey.self] = newValue }
    }
}

private struct ColorSliderStyleBody<Style: ColorSliderStyle>: View {
    let style: Style
    let configuration: ColorSliderStyleConfiguration

    var body: some View {
        style.makeBody(configuration: configuration)
    }
}

extension ColorSliderStyle {
    @MainActor
    internal func makeBodyErased(configuration: ColorSliderStyleConfiguration) -> AnyView {
        AnyView(ColorSliderStyleBody(style: self, configuration: configuration))
    }
}

// MARK: - View modifier

public extension View {
    /// Sets the style for color sliders within this view.
    ///
    /// Use this modifier to replace the default slider appearance with a custom
    /// implementation conforming to `ColorSliderStyle`.
    ///
    /// - Parameter style: The custom style to apply.
    /// - Returns: A view that utilizes the specified style for child sliders.
    func colorSliderStyle<S: ColorSliderStyle>(_ style: S) -> some View {
        environment(\.colorSliderStyle, style)
    }
}
