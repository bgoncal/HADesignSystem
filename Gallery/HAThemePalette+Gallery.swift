import HADesignSystemKit

/// Palettes that set only a card's surface, the way three kinds of community theme do. The values
/// are the gallery's own: enough to tell each variable apart in a picture.
extension HAThemePalette {
    private static let white30 = HAThemeRGBA(red: 255, green: 255, blue: 255, alpha: 0.3)

    /// A frosted look: no fill, a thin light border, a highlight inside the top edge and a soft
    /// shadow around.
    static let galleryGlass = surface(
        id: "gallery-glass",
        colors: [
            "ha-card-background": HAThemeRGBA(red: 255, green: 255, blue: 255, alpha: 0.18),
            "ha-card-border-color": HAThemeRGBA(red: 255, green: 255, blue: 255, alpha: 0.6),
        ],
        lengths: ["ha-card-border-radius": 18, "ha-card-border-width": 0.5],
        shadows: [
            HAThemeShadow(x: 0, y: 2, blur: 1, spread: -1, color: white30, isInset: true),
            HAThemeShadow(x: 0, y: 6, blur: 16, color: HAThemeRGBA(red: 0, green: 0, blue: 0, alpha: 0.25)),
        ]
    )

    /// A flat look: square corners, no border and `box-shadow: none`.
    static let galleryFlat = surface(
        id: "gallery-flat",
        colors: [:],
        lengths: ["ha-card-border-radius": 0, "ha-card-border-width": 0],
        shadows: []
    )

    /// A pill look: a radius larger than half a tile's height, a tinted fill, a coloured border
    /// and a coloured shadow pushed down and outwards.
    static let galleryPill = surface(
        id: "gallery-pill",
        colors: [
            "ha-card-background": HAThemeRGBA(red: 102, green: 102, blue: 136, alpha: 0.35),
            "ha-card-border-color": HAThemeRGBA(red: 102, green: 102, blue: 136),
        ],
        lengths: ["ha-card-border-radius": 34, "ha-card-border-width": 2],
        shadows: [
            HAThemeShadow(x: 4, y: 4, spread: 1, color: HAThemeRGBA(red: 102, green: 102, blue: 136, alpha: 0.5)),
        ]
    )

    /// Light text on dark cards in either mode, the way a theme for one mode alone sets it: with
    /// the system's text colours half of it could not be read.
    static let galleryNight: HAThemePalette = {
        let colors = [
            "primary-text-color": HAThemeRGBA(red: 255, green: 204, blue: 153),
            "secondary-text-color": HAThemeRGBA(red: 153, green: 153, blue: 204),
            "ha-card-background": HAThemeRGBA(red: 32, green: 32, blue: 60),
        ]
        let own = Set(colors.keys)
        return HAThemePalette(id: "gallery-night", light: colors, dark: colors, lightOwn: own, darkOwn: own)
    }()

    /// The night palette with the page and the lines a list is drawn with.
    static let galleryNightList = list(id: "gallery-night-list", colors: [
        "primary-text-color": HAThemeRGBA(red: 255, green: 204, blue: 153),
        "secondary-text-color": HAThemeRGBA(red: 153, green: 153, blue: 204),
        "primary-background-color": HAThemeRGBA(red: 0, green: 0, blue: 0),
        "card-background-color": HAThemeRGBA(red: 32, green: 32, blue: 60),
        "divider-color": HAThemeRGBA(red: 102, green: 102, blue: 136),
    ])

    /// Cards that let half of a coloured page through, with dark text.
    static let galleryGlassList = list(id: "gallery-glass-list", colors: [
        "primary-text-color": HAThemeRGBA(red: 32, green: 32, blue: 60),
        "secondary-text-color": HAThemeRGBA(red: 80, green: 80, blue: 120),
        "primary-background-color": HAThemeRGBA(red: 190, green: 215, blue: 240),
        "ha-card-background": HAThemeRGBA(red: 255, green: 255, blue: 255, alpha: 0.5),
        "divider-color": HAThemeRGBA(red: 32, green: 32, blue: 60, alpha: 0.2),
    ])

    /// The see-through surfaces of the glass palette, with the page behind them blurred.
    static let galleryFrosted: HAThemePalette = {
        let glass = HAThemePalette.galleryGlass
        let metrics = HAThemeMetrics(
            lengths: glass.lightMetrics.lengths,
            shadows: glass.lightMetrics.shadows,
            filters: ["ha-card-backdrop-filter": HABackdropFilter([.blur(8), .saturate(1.25)])]
        )
        return HAThemePalette(
            id: "gallery-frosted",
            light: glass.light,
            dark: glass.dark,
            lightMetrics: metrics,
            darkMetrics: metrics
        )
    }()

    /// A see-through dialog over a blurred page.
    static let galleryDialog: HAThemePalette = {
        let colors = ["ha-dialog-surface-background": HAThemeRGBA(red: 254, green: 220, blue: 200, alpha: 0.5)]
        let metrics = HAThemeMetrics(
            filters: ["ha-dialog-surface-backdrop-filter": HABackdropFilter([.blur(18), .saturate(1.2)])]
        )
        let own = Set(colors.keys)
        return HAThemePalette(
            id: "gallery-dialog",
            light: colors,
            dark: colors,
            lightMetrics: metrics,
            darkMetrics: metrics,
            lightOwn: own,
            darkOwn: own
        )
    }()

    /// The whole type scale a quarter larger, in a serif, and the radii doubled.
    static let galleryScales = metrics(id: "gallery-scales", HAThemeMetrics(
        lengths: [
            "ha-border-radius-sm": 8,
            "ha-border-radius-md": 16,
            "ha-border-radius-lg": 24,
            "ha-border-radius-xl": 32,
        ],
        numbers: ["ha-font-size-scale": 1.25, "ha-font-weight-normal": 500, "ha-font-weight-medium": 700],
        fontFamilies: ["ha-font-family-body": ["A font nobody has", "serif"]]
    ))

    /// A font iOS comes with, a tenth smaller, and square corners for whatever was round.
    static let gallerySquare = metrics(id: "gallery-square", HAThemeMetrics(
        lengths: [
            "ha-border-radius-sm": 0,
            "ha-border-radius-md": 0,
            "ha-border-radius-lg": 0,
            "ha-border-radius-pill": 0,
        ],
        numbers: ["ha-font-size-scale": 0.9],
        fontFamilies: ["ha-font-family-body": ["Avenir Next"], "ha-font-family-code": ["Courier New"]]
    ))

    private static func metrics(id: String, _ metrics: HAThemeMetrics) -> HAThemePalette {
        HAThemePalette(id: id, light: [:], dark: [:], lightMetrics: metrics, darkMetrics: metrics)
    }

    private static func list(id: String, colors: [String: HAThemeRGBA]) -> HAThemePalette {
        let own = Set(colors.keys)
        return HAThemePalette(id: id, light: colors, dark: colors, lightOwn: own, darkOwn: own)
    }

    private static func surface(
        id: String,
        colors: [String: HAThemeRGBA],
        lengths: [String: Double],
        shadows: [HAThemeShadow]
    ) -> HAThemePalette {
        let metrics = HAThemeMetrics(lengths: lengths, shadows: ["ha-card-box-shadow": shadows])
        return HAThemePalette(id: id, light: colors, dark: colors, lightMetrics: metrics, darkMetrics: metrics)
    }
}
