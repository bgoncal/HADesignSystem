import SwiftUI

/// The fonts of where a view is drawn, for what needs a `Font` rather than a view to put
/// ``SwiftUICore/View/haFont(_:)`` on: a part of a longer `Text`, a drawing.
public struct HAThemeFonts {
    let typography: HAThemeTypography?
    let dynamicTypeSize: DynamicTypeSize

    var isThemed: Bool {
        typography != nil
    }

    public func font(_ font: HAFont) -> Font {
        font.font(in: typography, dynamicTypeSize: dynamicTypeSize)
    }

    /// How much larger or smaller than the frontend's the theme has a size, for what makes room for
    /// text in points: a row's or a card's fixed height.
    public func factor(forSize size: CGFloat) -> CGFloat {
        typography?.factor(HAFontSizeToken(size: size)) ?? 1
    }
}

public extension EnvironmentValues {
    /// The fonts of text here: the theme's of this part of the screen, else the app's.
    var haFonts: HAThemeFonts {
        let palette = haThemePalette ?? HAThemeStore.current
        return HAThemeFonts(
            typography: palette?.typography(isDark: colorScheme == .dark),
            dynamicTypeSize: dynamicTypeSize
        )
    }
}
