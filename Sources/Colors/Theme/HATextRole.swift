import SwiftUI

/// What a piece of text is on a page, and with that which of a theme's text colours it is drawn in.
public enum HATextRole: CaseIterable, Sendable {
    /// `--primary-text-color`, the system's label colour without a theme.
    case primary
    /// `--secondary-text-color`, the system's secondary colour without a theme.
    case secondary
    /// The faintest text and glyphs, which the frontend draws in the secondary colour too.
    case tertiary

    /// The theme's colour for it, `nil` when the theme leaves the text of the frontend as it is.
    ///
    /// A theme that only has a primary text colour gives the other two a share of it, which is how
    /// the system makes its own.
    func color(in palette: HAThemePalette?, isDark: Bool) -> Color? {
        guard let palette else {
            return nil
        }
        let primary = palette.ownColor("primary-text-color", isDark: isDark).map(Color.init)
        let secondary = palette.ownColor("secondary-text-color", isDark: isDark).map(Color.init)
        switch self {
        case .primary:
            return primary
        case .secondary:
            return secondary ?? primary?.opacity(Self.secondaryShare)
        case .tertiary:
            return (secondary ?? primary?.opacity(Self.secondaryShare))?.opacity(Self.tertiaryShare)
        }
    }

    /// What it is without a theme.
    var systemColor: Color {
        #if os(watchOS)
        self == .primary ? .primary : .secondary
        #else
        switch self {
        case .primary: Color(uiColor: .label)
        case .secondary: Color(uiColor: .secondaryLabel)
        case .tertiary: Color(uiColor: .tertiaryLabel)
        }
        #endif
    }

    private static let secondaryShare = 0.65
    private static let tertiaryShare = 0.6
}
