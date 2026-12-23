#if os(iOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing

/// What a theme's `backdrop-filter` makes of the page behind its cards.
@MainActor
struct HABackdropFilterTests {
    private static let page = CGSize(width: 100, height: 60)

    /// A page black on its left half and white on its right.
    private static let halves = HAPageBackground(
        color: .black,
        layers: [HAPageBackgroundLayer(content: .gradient(HAPageBackgroundGradient(
            direction: .angle(90),
            stops: [
                .init(color: .black, location: 0),
                .init(color: .black, location: 0.5),
                .init(color: .white, location: 0.5),
                .init(color: .white, location: 1),
            ]
        )))]
    )

    /// Red, green and blue at a point of a page once filtered, 0 to 255.
    private func color(
        of background: HAPageBackground,
        filter: HABackdropFilter,
        at point: CGPoint
    ) throws -> [Double] {
        let picture = try #require(HAPageBackgroundModifier.picture(
            of: background,
            filter: filter,
            size: Self.page,
            palette: nil,
            colorScheme: .light
        ))
        #expect(picture.size == Self.page)
        let image = try #require(picture.cgImage)
        var pixel = [UInt8](repeating: 0, count: 4)
        let context = try #require(CGContext(
            data: &pixel,
            width: 1,
            height: 1,
            bitsPerComponent: 8,
            bytesPerRow: 4,
            space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        let scale = picture.scale
        context.interpolationQuality = .none
        context.draw(image, in: CGRect(
            x: -point.x * scale,
            y: -(Self.page.height - 1 - point.y) * scale,
            width: Self.page.width * scale,
            height: Self.page.height * scale
        ))
        return pixel.prefix(3).map(Double.init)
    }

    @Test func stepsThatChangeNothingAreLeftOut() {
        #expect(HABackdropFilter([.blur(0), .contrast(1), .saturate(1), .brightness(1)]).isNone)
        #expect(HABackdropFilter([.blur(8), .contrast(1)]).steps == [.blur(8)])
        #expect(HABackdropFilter.none.isNone)
    }

    @Test func blursAddUpByTheirSquares() {
        #expect(HABackdropFilter([.blur(3), .saturate(2), .blur(4)]).blurRadius == 5)
    }

    /// The radius is the blur's standard deviation, as in CSS: one of it away from an edge between
    /// black and white is 84% of the way to white.
    @Test func aBlurIsAsWideAsTheThemeSays() throws {
        let filter = HABackdropFilter([.blur(8)])
        let near = try color(of: Self.halves, filter: filter, at: CGPoint(x: 58, y: 30))[0] / 255
        #expect(abs(near - 0.84) < 0.04)
        let far = try color(of: Self.halves, filter: filter, at: CGPoint(x: 99, y: 0))[0]
        #expect(far > 250)
    }

    /// `saturate(1.5)` of (200, 100, 100), by the matrix of the Filter Effects specification.
    @Test func saturationIsTheBrowsers() throws {
        let page = HAPageBackground(color: Color(red: 200 / 255, green: 100 / 255, blue: 100 / 255))
        let color = try color(of: page, filter: HABackdropFilter([.saturate(1.5)]), at: CGPoint(x: 50, y: 30))
        for (channel, expected) in zip(color, [239.35, 89.35, 89.35]) {
            #expect(abs(channel - expected) < 3)
        }
    }

    @Test func brightnessAndContrastAreTheBrowsers() throws {
        let page = HAPageBackground(color: Color(red: 200 / 255, green: 100 / 255, blue: 50 / 255))
        let darker = try color(of: page, filter: HABackdropFilter([.brightness(0.5)]), at: CGPoint(x: 50, y: 30))
        for (channel, expected) in zip(darker, [100.0, 50, 25]) {
            #expect(abs(channel - expected) < 3)
        }
        let flatter = try color(of: page, filter: HABackdropFilter([.contrast(0.5)]), at: CGPoint(x: 50, y: 30))
        for (channel, expected) in zip(flatter, [163.75, 113.75, 88.75]) {
            #expect(abs(channel - expected) < 3)
        }
    }

    /// A page is drawn before its theme's pictures and gradients are there: its cards have to show the
    /// background it ends up with, not the plain colour it started from.
    @Test func cardsFollowABackgroundThatComesLater() async throws {
        let seen = SeenBackdrop()
        let palette = HAThemePalette(
            id: "later",
            light: [:],
            dark: [:],
            lightMetrics: HAThemeMetrics(filters: ["ha-card-backdrop-filter": HABackdropFilter([.blur(2)])])
        )
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        func page(_ background: HAPageBackground) -> some View {
            BackdropProbe(seen: seen)
                .haPageBackground(background)
                .environment(\.haThemePalette, palette)
                .environment(\.colorScheme, .light)
        }
        let host = UIHostingController(rootView: page(HAPageBackground(color: .black)))
        window.rootViewController = host
        window.isHidden = false
        defer { window.isHidden = true }
        try await waitUntil { seen.picture != nil }
        let first = try #require(seen.picture)
        host.rootView = page(Self.halves)
        try await waitUntil { seen.picture !== first }
        let picture = try #require(seen.picture?.cgImage)
        let right = try #require(picture.cropping(to: CGRect(
            x: picture.width - 1,
            y: picture.height / 2,
            width: 1,
            height: 1
        )))
        #expect(try brightness(of: right) > 0.95)
    }

    private func waitUntil(_ condition: () -> Bool) async throws {
        for _ in 0 ..< 200 where !condition() {
            try await Task.sleep(nanoseconds: 20_000_000)
        }
        #expect(condition())
    }

    private func brightness(of pixel: CGImage) throws -> Double {
        var value = [UInt8](repeating: 0, count: 1)
        let context = try #require(CGContext(
            data: &value,
            width: 1,
            height: 1,
            bitsPerComponent: 8,
            bytesPerRow: 1,
            space: CGColorSpaceCreateDeviceGray(),
            bitmapInfo: CGImageAlphaInfo.none.rawValue
        ))
        context.draw(pixel, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        return Double(value[0]) / 255
    }

    @Test func aPaletteHasItsFiltersByMode() {
        let filter = HABackdropFilter([.blur(8)])
        let palette = HAThemePalette(
            id: "filters",
            light: [:],
            dark: [:],
            lightMetrics: HAThemeMetrics(filters: ["ha-card-backdrop-filter": filter]),
            darkMetrics: HAThemeMetrics(filters: ["ha-card-backdrop-filter": .none])
        )
        #expect(palette.filter("--ha-card-backdrop-filter", isDark: false) == filter)
        #expect(palette.filter("ha-card-backdrop-filter", isDark: true) == HABackdropFilter.none)
        #expect(palette.filter("ha-dialog-surface-backdrop-filter", isDark: false) == nil)
        #expect(HACardSurface(palette: palette, isDark: false).backdropFilter == filter)
        #expect(HACardSurface(palette: nil, isDark: false).backdropFilter.isNone)
    }
}

/// What a card on the page has behind it.
@MainActor
private final class SeenBackdrop {
    var picture: UIImage?
}

private struct BackdropProbe: View {
    @Environment(\.haPageBackdrop) private var backdrop
    let seen: SeenBackdrop

    var body: some View {
        seen.picture = backdrop?.picture
        return Color.clear
    }
}
#endif
