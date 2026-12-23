import SwiftUI

/// The frontend's font weights, `--ha-font-weight-*`. Its `-body`, `-heading` and `-action` are
/// declared too, but nothing in the frontend reads them.
enum HAFontWeightToken: String, CaseIterable {
    case light = "ha-font-weight-light"
    case normal = "ha-font-weight-normal"
    case medium = "ha-font-weight-medium"
    case bold = "ha-font-weight-bold"

    var defaultWeight: Double {
        switch self {
        case .light: 300
        case .normal: 400
        case .medium: 500
        case .bold: 700
        }
    }

    /// The token a weight of the design system's is: semibold is the system's weight for what the
    /// frontend has bold.
    init(weight: Font.Weight) {
        switch weight {
        case .ultraLight, .thin, .light: self = .light
        case .medium: self = .medium
        case .semibold, .bold, .heavy, .black: self = .bold
        default: self = .normal
        }
    }
}

extension Font.Weight {
    /// A CSS `font-weight`, `400` or `650`, as the nearest weight the system has.
    init(css value: Double) {
        switch value {
        case ..<150: self = .ultraLight
        case ..<250: self = .thin
        case ..<350: self = .light
        case ..<450: self = .regular
        case ..<550: self = .medium
        case ..<650: self = .semibold
        case ..<750: self = .bold
        case ..<850: self = .heavy
        default: self = .black
        }
    }
}
