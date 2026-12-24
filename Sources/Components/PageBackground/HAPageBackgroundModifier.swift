#if !os(watchOS)
import SwiftUI

/// See ``SwiftUICore/View/haPageBackground(_:)``.
struct HAPageBackgroundModifier: ViewModifier {
    /// What the filtered picture depends on.
    private struct Source: Equatable {
        let filter: HABackdropFilter
        let background: HAPageBackground
        let palette: HAThemePalette?
        let isDark: Bool
        /// What the background is laid out over.
        let size: CGSize
        let scrolls: Bool
    }

    @Environment(\.haThemePalette) private var environmentPalette
    @Environment(\.colorScheme) private var colorScheme
    /// The page from edge to edge.
    @State private var frame = CGRect.zero
    /// The page without what the bars cover.
    @State private var safeSize = CGSize.zero
    /// `nil` on a page that does not say what scrolls.
    @State private var contentHeight: CGFloat?
    @State private var backdrop: HAPageBackdrop?
    @State private var barColorScheme: ColorScheme?

    let background: HAPageBackground

    func body(content: Content) -> some View {
        let source = source
        let scrolling = scrolling
        content
            .environment(\.haPageBackdrop, backdrop)
            .environment(\.haPageScrollingBackground, scrolling)
            .onPreferenceChange(HAPageContentHeightKey.self) { height in
                contentHeight = height?.rounded(.up)
            }
            // A page inside another is not that one's content.
            .transformPreference(HAPageContentHeightKey.self) { $0 = nil }
            .background {
                Color.clear
                    .onGeometryChange(for: CGSize.self) { proxy in
                        proxy.size
                    } action: { size in
                        safeSize = size
                    }
            }
            .background {
                HAPageBackgroundView(scrolling == nil ? background : background.withoutLayers)
                    .animation(.easeOut(duration: 0.2), value: background.layers.count)
                    .onGeometryChange(for: CGRect.self) { proxy in
                        proxy.frame(in: .named(HAPageBackdrop.space))
                    } action: { frame in
                        self.frame = frame
                    }
                    .ignoresSafeArea()
            }
            .coordinateSpace(name: HAPageBackdrop.space)
            // The bar's title and buttons only: the system picks the colour of the phone's clock and
            // battery itself, white over a black page but black over a dark picture.
            .toolbarColorScheme(barColorScheme, for: .navigationBar)
            .onAppear { update(source) }
            .onChange(of: source) { update($0) }
            .onChange(of: frame) { frame in
                if let backdrop, backdrop.frame.size == source.size {
                    self.backdrop = HAPageBackdrop(
                        filter: backdrop.filter,
                        picture: backdrop.picture,
                        frame: CGRect(origin: frame.origin, size: source.size),
                        scrolls: backdrop.scrolls
                    )
                }
            }
    }

    /// The background, for the content to draw. `nil` when the page draws it itself: it is fixed, or
    /// nothing says what scrolls.
    private var scrolling: HAPageScrollingBackground? {
        guard !background.isFixed, let contentHeight, frame.width > 0, frame.height > 0 else {
            return nil
        }
        return HAPageScrollingBackground(
            background: background,
            page: frame,
            layoutSize: HAPageScrollingBackground.layoutSize(
                page: frame,
                safeSize: safeSize,
                contentHeight: contentHeight
            )
        )
    }

    private var source: Source {
        let palette = environmentPalette ?? HAThemeStore.current
        let scrolling = scrolling
        let isDark = colorScheme == .dark
        return Source(
            filter: palette?.filter("ha-card-backdrop-filter", isDark: isDark) ?? .none,
            background: background,
            palette: palette,
            isDark: isDark,
            size: scrolling?.layoutSize ?? frame.size,
            scrolls: scrolling != nil
        )
    }

    /// Everything is read from what is given: when a value changes, the closure told of it still has
    /// the view from before the change, whose background is the one the page had.
    private func update(_ source: Source) {
        barColorScheme = source.background.barColorScheme(
            size: source.size,
            palette: source.palette,
            colorScheme: source.isDark ? .dark : .light
        )
        guard !source.filter.isNone, source.size.width > 0, source.size.height > 0 else {
            backdrop = nil
            return
        }
        let picture = Self.picture(
            of: source.background,
            filter: source.filter,
            size: source.size,
            palette: source.palette,
            colorScheme: source.isDark ? .dark : .light
        )
        backdrop = picture.map { picture in
            HAPageBackdrop(
                filter: source.filter,
                picture: picture,
                frame: CGRect(origin: frame.origin, size: source.size),
                scrolls: source.scrolls
            )
        }
    }

    /// The longest side the filtered picture can have, in pixels: what every device can draw.
    private static let longestSide: CGFloat = 8192
    /// The most pixels it can have, which is 64 MB of them.
    private static let mostPixels: CGFloat = 16_000_000

    /// The filtered picture's pixels to a point: fewer for a background that is many screens tall.
    static func scale(of size: CGSize, filter: HABackdropFilter) -> CGFloat {
        // A blur leaves nothing finer than this to see.
        let wanted: CGFloat = filter.blurRadius >= 2 ? 1 : 2
        return min(
            wanted,
            longestSide / max(size.width, size.height),
            (mostPixels / (size.width * size.height)).squareRoot()
        )
    }

    /// The page's background as it is drawn, with the filter over it.
    static func picture(
        of background: HAPageBackground,
        filter: HABackdropFilter,
        size: CGSize,
        palette: HAThemePalette?,
        colorScheme: ColorScheme
    ) -> UIImage? {
        let renderer = ImageRenderer(
            content: HAPageBackgroundView(background)
                .frame(width: size.width, height: size.height)
                .environment(\.haThemePalette, palette)
                .environment(\.colorScheme, colorScheme)
        )
        renderer.isOpaque = true
        renderer.scale = scale(of: size, filter: filter)
        guard let page = renderer.cgImage, let filtered = filter.apply(to: page, scale: renderer.scale) else {
            return nil
        }
        return UIImage(cgImage: filtered, scale: renderer.scale, orientation: .up)
    }
}

public extension View {
    /// Puts a background behind a page, from edge to edge. It stays where it is while the page
    /// scrolls over it, or scrolls with the page's content when it is not
    /// ``HAPageBackground/isFixed`` and the content is marked with ``haPageBackgroundContent()``.
    /// The see-through cards of a theme that blurs behind them (`--ha-card-backdrop-filter`) show it
    /// blurred.
    func haPageBackground(_ background: HAPageBackground) -> some View {
        modifier(HAPageBackgroundModifier(background: background))
    }

    /// Takes a view out of the page it was opened from, for a sheet: the page is not behind it.
    func haLeavesPageBackground() -> some View {
        environment(\.haPageBackdrop, nil)
            .environment(\.haPageScrollingBackground, nil)
    }
}
#endif
