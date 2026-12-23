import SwiftUI

/// The frontend's font sizes, `--ha-font-size-*`.
enum HAFontSizeToken: String, CaseIterable {
    case extraSmall = "ha-font-size-xs"
    case small = "ha-font-size-s"
    case medium = "ha-font-size-m"
    case large = "ha-font-size-l"
    case extraLarge = "ha-font-size-xl"
    case extraLarge2 = "ha-font-size-2xl"
    case extraLarge3 = "ha-font-size-3xl"
    case extraLarge4 = "ha-font-size-4xl"
    case extraLarge5 = "ha-font-size-5xl"

    /// What the frontend has it at, in points.
    var defaultSize: Double {
        switch self {
        case .extraSmall: 10
        case .small: 12
        case .medium: 14
        case .large: 16
        case .extraLarge: 20
        case .extraLarge2: 24
        case .extraLarge3: 28
        case .extraLarge4: 32
        case .extraLarge5: 40
        }
    }

    /// The token a size of the design system's is: the frontend's sizes are ported as they are, and
    /// one between two of them goes with the nearest, the smaller when it is halfway.
    init(size: CGFloat) {
        self = Self.allCases.min { abs($0.defaultSize - size) < abs($1.defaultSize - size) } ?? .medium
    }

    /// The token of the text the frontend has where iOS has this style: the system's body text is
    /// larger than the frontend's.
    init(style: Font.TextStyle) {
        switch style {
        case .largeTitle: self = .extraLarge4
        case .title: self = .extraLarge3
        case .title2: self = .extraLarge2
        case .title3: self = .extraLarge
        case .headline: self = .large
        case .body, .callout, .subheadline: self = .medium
        case .footnote, .caption: self = .small
        case .caption2: self = .extraSmall
        @unknown default: self = .medium
        }
    }
}
