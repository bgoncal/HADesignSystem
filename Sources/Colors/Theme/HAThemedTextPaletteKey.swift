import SwiftUI

/// The theme whose text colours apply here: set by the surfaces that are drawn in the theme, and
/// `nil` everywhere else, so that a theme's light text never lands on a system list's white rows.
struct HAThemedTextPaletteKey: EnvironmentKey {
    static let defaultValue: HAThemePalette? = nil
}

extension EnvironmentValues {
    var haThemedTextPalette: HAThemePalette? {
        get { self[HAThemedTextPaletteKey.self] }
        set { self[HAThemedTextPaletteKey.self] = newValue }
    }
}
