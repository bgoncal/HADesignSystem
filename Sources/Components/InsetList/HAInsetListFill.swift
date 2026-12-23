#if !os(watchOS)
import SwiftUI

/// The two grounds of an ``HAInsetList``, for a page that is laid out by hand to look like one. They
/// are the system's grouped backgrounds without a theme.
public enum HAInsetListFill: ShapeStyle {
    /// Behind the sections.
    case page
    /// Under a section's rows.
    case card

    public func resolve(in environment: EnvironmentValues) -> Color {
        let colors = HAInsetListColors(
            palette: environment.haThemePalette ?? HAThemeStore.current,
            isDark: environment.colorScheme == .dark
        )
        switch self {
        case .page:
            return colors.map { Color($0.page) } ?? Color(uiColor: .systemGroupedBackground)
        case .card:
            return colors.map { Color($0.card) } ?? Color(uiColor: .secondarySystemGroupedBackground)
        }
    }
}
#endif
