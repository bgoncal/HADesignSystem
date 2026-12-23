/// The texts a theme has variables of its own for, which go before the scale's.
enum HAFontRole: CaseIterable, Sendable {
    case cardHeader
    case headingCardTitle
    case headingCardSubtitle

    var sizeVariable: String {
        switch self {
        case .cardHeader: "ha-card-header-font-size"
        case .headingCardTitle: "ha-heading-card-title-font-size"
        case .headingCardSubtitle: "ha-heading-card-subtitle-font-size"
        }
    }

    var weightVariable: String? {
        switch self {
        case .cardHeader: nil
        case .headingCardTitle: "ha-heading-card-title-font-weight"
        case .headingCardSubtitle: "ha-heading-card-subtitle-font-weight"
        }
    }

    /// The size of the scale it falls back to.
    var token: HAFontSizeToken {
        switch self {
        case .cardHeader: .extraLarge2
        case .headingCardTitle: .large
        case .headingCardSubtitle: .medium
        }
    }
}
