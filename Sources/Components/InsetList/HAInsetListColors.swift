#if !os(watchOS)
import SwiftUI

/// The colours of a list of the system's under a theme: the page behind it, the cards its sections
/// are drawn on, the lines between the rows, and the text on both.
///
/// They are the theme's all together or not at all. A theme's light text on the system's white rows
/// cannot be read, and neither can the system's black text on a theme's dark cards.
struct HAInsetListColors {
    let page: HAThemeRGBA
    let card: HAThemeRGBA
    let separator: HAThemeRGBA?
    /// Whether the cards are dark, which a theme for one mode alone decides whatever mode the app is
    /// in. What the system draws in the list (switches, the arrows of links, its own greys) follows
    /// it.
    let isDark: Bool
    /// The theme as it is in the app's mode, for both: the list draws in the mode of its cards.
    let palette: HAThemePalette

    /// `nil` when the theme says nothing of pages, cards or text: the list is the system's own.
    init?(palette: HAThemePalette?, isDark: Bool) {
        guard let palette,
              Self.variables.contains(where: { palette.ownColor($0, isDark: isDark) != nil }),
              let page = palette.color("primary-background-color", isDark: isDark),
              let text = palette.color("primary-text-color", isDark: isDark) else {
            return nil
        }
        let base = isDark ? HAThemeRGBA(red: 0, green: 0, blue: 0) : HAThemeRGBA(red: 255, green: 255, blue: 255)
        let opaquePage = page.over(base)
        // A theme whose cards are clear, for a picture to show through them, still has a colour for
        // the surfaces that are not. A list has no picture behind it, and without a colour its
        // sections could not be told apart.
        let card = Self.cardVariables.lazy
            .compactMap { palette.color($0, isDark: isDark) }
            .first { $0.alpha > 0 } ?? opaquePage
        self.page = opaquePage
        self.card = card.over(opaquePage)
        self.separator = palette.ownColor("divider-color", isDark: isDark)
        self.isDark = text.over(self.card).luminance > self.card.luminance
        self.palette = palette.fixed(toDark: isDark)
    }

    private static let cardVariables = ["ha-card-background", "card-background-color"]
    private static let variables = ["primary-background-color", "primary-text-color"] + cardVariables
}
#endif
