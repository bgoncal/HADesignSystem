import SwiftUI

extension Color {
    /// A theme's colour as SwiftUI draws it.
    init(_ color: HAThemeRGBA) {
        self.init(.sRGB, red: color.red / 255, green: color.green / 255, blue: color.blue / 255, opacity: color.alpha)
    }
}
