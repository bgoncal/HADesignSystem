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
        let size: CGSize
    }

    @Environment(\.haThemePalette) private var environmentPalette
    @Environment(\.colorScheme) private var colorScheme
    @State private var frame = CGRect.zero
    @State private var backdrop: HAPageBackdrop?
    @State private var barColorScheme: ColorScheme?

    let background: HAPageBackground

    func body(content: Content) -> some View {
        let source = source
        content
            .environment(\.haPageBackdrop, backdrop)
            .background {
                HAPageBackgroundView(background)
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
                if let backdrop, backdrop.frame.size == frame.size {
                    self.backdrop = HAPageBackdrop(filter: backdrop.filter, picture: backdrop.picture, frame: frame)
                }
            }
    }

    private var source: Source {
        let palette = environmentPalette ?? HAThemeStore.current
        let isDark = colorScheme == .dark
        return Source(
            filter: palette?.filter("ha-card-backdrop-filter", isDark: isDark) ?? .none,
            background: background,
            palette: palette,
            isDark: isDark,
            size: frame.size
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
        backdrop = picture.map { HAPageBackdrop(filter: source.filter, picture: $0, frame: frame) }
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
        // A blur leaves nothing finer than this to see.
        renderer.scale = filter.blurRadius >= 2 ? 1 : 2
        guard let page = renderer.cgImage, let filtered = filter.apply(to: page, scale: renderer.scale) else {
            return nil
        }
        return UIImage(cgImage: filtered, scale: renderer.scale, orientation: .up)
    }
}

public extension View {
    /// Puts a background behind a page, from edge to edge. It stays where it is while the page
    /// scrolls over it, and the see-through cards of a theme that blurs behind them
    /// (`--ha-card-backdrop-filter`) show it blurred.
    func haPageBackground(_ background: HAPageBackground) -> some View {
        modifier(HAPageBackgroundModifier(background: background))
    }

    /// Takes a view out of the page it was opened from, for a sheet: the page is not behind it.
    func haLeavesPageBackground() -> some View {
        environment(\.haPageBackdrop, nil)
    }
}
#endif
