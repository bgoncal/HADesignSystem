#if os(iOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing

/// Which scheme the clock and the navigation bar over a page are drawn in.
@MainActor
@Suite("Bar over a page's background")
struct HAPageBackgroundBarColorSchemeTests {
    private static let phone = CGSize(width: 402, height: 874)
    private static let theme = HAThemePalette(id: "test", light: [:], dark: [:])

    /// A page of one colour above and another below.
    private func page(top: Color, bottom: Color) -> HAPageBackground {
        HAPageBackground(color: .gray, layers: [HAPageBackgroundLayer(content: .gradient(HAPageBackgroundGradient(
            direction: .angle(180),
            stops: [
                .init(color: top, location: 0),
                .init(color: top, location: 0.3),
                .init(color: bottom, location: 0.3),
                .init(color: bottom, location: 1),
            ]
        )))])
    }

    @Test("Over a dark picture in light mode the clock is white")
    func darkPictureInLightMode() {
        let scheme = page(top: .black, bottom: .white)
            .barColorScheme(size: Self.phone, palette: nil, colorScheme: .light)
        #expect(scheme == .dark)
    }

    @Test("Only the top of the page counts")
    func lightTop() {
        let scheme = page(top: .white, bottom: .black)
        #expect(scheme.barColorScheme(size: Self.phone, palette: nil, colorScheme: .light) == nil)
        #expect(scheme.barColorScheme(size: Self.phone, palette: nil, colorScheme: .dark) == .light)
    }

    @Test("A theme's dark page in light mode counts as a picture does")
    func darkColour() {
        let background = HAPageBackground(color: .black)
        #expect(background.barColorScheme(size: Self.phone, palette: Self.theme, colorScheme: .light) == .dark)
    }

    @Test("Without a theme and a picture the bar is the app's")
    func plain() {
        let background = HAPageBackground(color: .black)
        #expect(background.barColorScheme(size: Self.phone, palette: nil, colorScheme: .light) == nil)
    }
}
#endif
