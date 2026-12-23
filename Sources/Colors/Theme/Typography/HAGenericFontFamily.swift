import SwiftUI

/// The family names CSS gives a meaning rather than a font, and the ones that stand for the
/// system's font on Apple's platforms.
enum HAGenericFontFamily: String, CaseIterable {
    case appleSystem = "-apple-system"
    case blinkMacSystemFont = "blinkmacsystemfont"
    case systemUI = "system-ui"
    case uiSansSerif = "ui-sans-serif"
    case sansSerif = "sans-serif"
    case uiSerif = "ui-serif"
    case serif
    case uiMonospace = "ui-monospace"
    case monospace
    case uiRounded = "ui-rounded"

    var family: HAFontFamily {
        switch self {
        case .appleSystem, .blinkMacSystemFont, .systemUI, .uiSansSerif, .sansSerif: .system
        case .uiSerif, .serif: .systemDesign(.serif)
        case .uiMonospace, .monospace: .systemDesign(.monospaced)
        case .uiRounded: .systemDesign(.rounded)
        }
    }
}
