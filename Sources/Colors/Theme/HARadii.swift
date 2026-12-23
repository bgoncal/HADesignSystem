import SwiftUI

/// The corner radii of where a view is drawn: the design system's, with the theme's
/// `--ha-border-radius-*` in their place.
///
/// A component is given one of ``DesignSystem/CornerRadius`` and asks for the theme's right where it
/// draws: `RoundedRectangle(cornerRadius: radii(cornerRadius))`.
public struct HARadii {
    let palette: HAThemePalette?
    let isDark: Bool

    /// The theme's radius for one of the frontend's, by what the frontend has it at. One that is
    /// none of those stays as it is.
    ///
    /// - Parameter variable: the component's own, which goes before the scale's.
    public func callAsFunction(_ radius: CGFloat, for variable: String? = nil) -> CGFloat {
        if let own = variable.flatMap(length) {
            return own
        }
        guard palette != nil, let token = HARadiusToken(radius: radius) else {
            return radius
        }
        return length(token.rawValue) ?? radius
    }

    /// The radius of what the frontend rounds into a pill, which a theme can make a plain corner.
    /// `nil` keeps the pill.
    ///
    /// - Parameter variable: the component's own, which goes before `--ha-border-radius-pill`.
    public func pill(_ variable: String? = nil) -> CGFloat? {
        variable.flatMap(length) ?? length("ha-border-radius-pill")
    }

    /// The corners of a card: `--ha-card-border-radius`, else `--ha-border-radius-lg`.
    public var card: CGFloat {
        card(otherwise: DesignSystem.CornerRadius.oneAndHalf)
    }

    /// The corners of what the frontend rounds as a card and the design system less than one.
    ///
    /// - Parameter radius: what it has when the theme says nothing about cards.
    func card(otherwise radius: CGFloat) -> CGFloat {
        length("ha-card-border-radius") ?? length(HARadiusToken.large.rawValue) ?? radius
    }

    // A negative radius is not valid CSS, and the browser falls back from it too.
    private func length(_ variable: String) -> CGFloat? {
        palette?.length(variable, isDark: isDark).flatMap { $0 >= 0 ? CGFloat($0) : nil }
    }
}

public extension EnvironmentValues {
    /// The corner radii here: the theme's of this part of the screen, else the app's.
    var haRadii: HARadii {
        HARadii(palette: haThemePalette ?? HAThemeStore.current, isDark: colorScheme == .dark)
    }
}
