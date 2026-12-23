#if !os(watchOS)
import SwiftUI

/// A card's surface: the design system's own background, radius, border and shadow, with whatever
/// the theme sets for the frontend's `ha-card` in their place.
///
/// `ha-card` reads `--ha-card-background`, `--ha-card-border-radius`, `--ha-card-border-width`,
/// `--ha-card-border-color`, `--ha-card-box-shadow` and `--ha-card-backdrop-filter`. A variable the
/// theme leaves alone, or sets to what cannot be drawn here (a gradient for a background, a `calc()`
/// for a radius), keeps the design system's value, which is the frontend's default.
struct HACardSurface {
    let background: Color
    let border: Color
    let cornerRadius: CGFloat
    let borderWidth: CGFloat
    /// The theme's shadows, none when it says `none`. `nil` leaves the card its own: a shadow
    /// when it is raised, nothing otherwise.
    let shadows: [HAThemeShadow]?
    /// What the theme does to what shows through the card.
    let backdropFilter: HABackdropFilter

    /// - Parameter palette: the theme of where the card is drawn; `nil` is the frontend's own.
    init(palette: HAThemePalette?, isDark: Bool) {
        let radius = palette?.length("ha-card-border-radius", isDark: isDark)
        let width = palette?.length("ha-card-border-width", isDark: isDark)
        self.background = palette?.color("ha-card-background", isDark: isDark).map(Color.init) ?? .haCardBackground
        self.border = palette?.color("ha-card-border-color", isDark: isDark).map(Color.init) ?? .haDivider
        // A negative radius or width is not valid CSS, and the browser falls back from it too.
        self.cornerRadius = radius.flatMap { $0 >= 0 ? CGFloat($0) : nil } ?? DesignSystem.CornerRadius.oneAndHalf
        self.borderWidth = width.flatMap { $0 >= 0 ? CGFloat($0) : nil } ?? DesignSystem.Border.Width.default
        self.shadows = palette?.shadows("ha-card-box-shadow", isDark: isDark)
        self.backdropFilter = palette?.filter("ha-card-backdrop-filter", isDark: isDark) ?? .none
    }

    var outerShadows: [HAThemeShadow] {
        (shadows ?? []).filter { !$0.isInset }
    }

    var insetShadows: [HAThemeShadow] {
        (shadows ?? []).filter(\.isInset)
    }
}
#endif
