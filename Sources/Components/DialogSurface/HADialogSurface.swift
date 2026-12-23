#if !os(watchOS)
import SwiftUI

/// What a theme draws a dialog on, as the frontend's `ha-bottom-sheet` reads it on a phone: its own
/// variables, then the dialog's, then the card's colour.
struct HADialogSurface: Equatable {
    /// How much of what is behind a see-through dialog the system's material lets through.
    enum Blur: Equatable {
        case none
        case thin
        case regular
        case thick
    }

    /// The card's own can be see-through too, and then the dialog is.
    private static let colorVariables = [
        "ha-bottom-sheet-surface-background",
        "ha-dialog-surface-background",
        "card-background-color",
    ]

    /// The colour of the surface, `nil` when the theme has none of its own.
    let color: HAThemeRGBA?
    /// The radius of the corners, `nil` when the system's stay.
    let cornerRadius: Double?
    /// What stands in for the theme's filter behind a see-through surface.
    let blur: Blur

    init(palette: HAThemePalette?, isDark: Bool) {
        color = Self.colorVariables.lazy
            .compactMap { palette?.ownColor($0, isDark: isDark) }
            .first
        cornerRadius = ["ha-bottom-sheet-border-radius", "ha-dialog-border-radius", "ha-border-radius-2xl"].lazy
            .compactMap { palette?.length($0, isDark: isDark) }
            .first
        let filter = ["ha-bottom-sheet-surface-backdrop-filter", "ha-dialog-surface-backdrop-filter"].lazy
            .compactMap { palette?.filter($0, isDark: isDark) }
            .first
        blur = Self.blur(for: filter)
    }

    /// Whether what is behind the sheet shows through it.
    var isSeeThrough: Bool {
        color.map { $0.alpha < 1 } ?? false
    }

    /// A material's blur cannot be set, only chosen: the nearest of three.
    private static func blur(for filter: HABackdropFilter?) -> Blur {
        switch filter?.blurRadius ?? 0 {
        case ...0: .none
        case ..<10: .thin
        case ..<25: .regular
        default: .thick
        }
    }
}
#endif
