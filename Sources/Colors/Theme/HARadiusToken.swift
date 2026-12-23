import Foundation

/// The frontend's corner radii, `--ha-border-radius-*`. `-square` is not here: nothing would be
/// drawn differently by a theme that rounds what is square on purpose.
enum HARadiusToken: String, CaseIterable {
    case small = "ha-border-radius-sm"
    case medium = "ha-border-radius-md"
    case large = "ha-border-radius-lg"
    case extraLarge = "ha-border-radius-xl"
    case extraLarge2 = "ha-border-radius-2xl"
    case extraLarge3 = "ha-border-radius-3xl"
    case extraLarge4 = "ha-border-radius-4xl"
    case extraLarge5 = "ha-border-radius-5xl"
    case extraLarge6 = "ha-border-radius-6xl"

    /// What the frontend has it at, in points. No two are the same, so a radius says which it is.
    var defaultRadius: Double {
        switch self {
        case .small: 4
        case .medium: 8
        case .large: 12
        case .extraLarge: 16
        case .extraLarge2: 20
        case .extraLarge3: 24
        case .extraLarge4: 28
        case .extraLarge5: 32
        case .extraLarge6: 36
        }
    }

    init?(radius: CGFloat) {
        guard let token = Self.allCases.first(where: { $0.defaultRadius == radius }) else {
            return nil
        }
        self = token
    }
}
