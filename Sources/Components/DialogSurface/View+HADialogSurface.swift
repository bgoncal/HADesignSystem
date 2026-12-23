#if !os(watchOS)
import SwiftUI

public extension View {
    /// Draws a screen of a dialog on the theme's dialog surface
    /// (`--ha-bottom-sheet-surface-background`, `--ha-dialog-surface-background`), or on the card's
    /// colour when the theme has none. The sheet the screen is in has to say
    /// ``SwiftUICore/View/haDialogSheet()`` for a see-through surface to have something behind it.
    func haDialogSurface() -> some View {
        modifier(HADialogScreenModifier())
    }

    /// Gives a sheet the corners and, when it is see-through, the surface of the theme's dialogs,
    /// with a system material where the theme blurs what is behind it. It goes on what the sheet
    /// holds, outside its navigation stack. Without a theme that sets any of it the sheet is the
    /// system's.
    func haDialogSheet() -> some View {
        modifier(HADialogSheetModifier())
    }
}
#endif
