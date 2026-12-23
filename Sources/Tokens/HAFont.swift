import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// A font of the design system: one of the system's text styles or a size of the frontend's, which
/// a theme can give another family, size or weight. ``SwiftUICore/View/haFont(_:)`` draws a text in it.
///
/// It is written as SwiftUI's `Font` is (`.footnote.weight(.semibold)`,
/// `.system(size: 14, weight: .medium)`) and is that very font without a theme that changes text.
///
/// Frontend counterpart: `--ha-font-family-*`, `--ha-font-size-*` and `--ha-font-weight-*`.
public struct HAFont: Equatable, Sendable {
    enum Size: Equatable, Sendable {
        case style(Font.TextStyle)
        /// In points, the same at every text size of the device's.
        case fixed(CGFloat)
    }

    private let size: Size
    private var weight: Font.Weight?
    private var design: Font.Design?
    private var isBold = false
    private var isItalic = false
    private var isMonospaced = false
    private var hasMonospacedDigits = false
    private var role: HAFontRole?

    private init(size: Size, weight: Font.Weight? = nil, design: Font.Design? = nil) {
        self.size = size
        self.weight = weight
        self.design = design
    }

    public static let largeTitle = HAFont(size: .style(.largeTitle))
    public static let title = HAFont(size: .style(.title))
    public static let title2 = HAFont(size: .style(.title2))
    public static let title3 = HAFont(size: .style(.title3))
    public static let headline = HAFont(size: .style(.headline))
    public static let body = HAFont(size: .style(.body))
    public static let callout = HAFont(size: .style(.callout))
    public static let subheadline = HAFont(size: .style(.subheadline))
    public static let footnote = HAFont(size: .style(.footnote))
    public static let caption = HAFont(size: .style(.caption))
    public static let caption2 = HAFont(size: .style(.caption2))
    /// 10pt, at every text size of the device's.
    public static let caption3 = HAFont.system(size: 10)
    /// A card's title: `--ha-card-header-font-family` and `--ha-card-header-font-size` under a theme.
    public static let cardHeader = HAFont.title2.with { $0.role = .cardHeader }
    /// A heading card's title: `--ha-heading-card-title-font-size` and `-weight` under a theme.
    static let headingCardTitle = HAFont.system(size: 16).with { $0.role = .headingCardTitle }
    /// A heading card's subtitle: `--ha-heading-card-subtitle-font-size` and `-weight` under a theme.
    static let headingCardSubtitle = HAFont.system(size: 14, weight: .medium).with { $0.role = .headingCardSubtitle }

    public static func system(size: CGFloat, weight: Font.Weight? = nil, design: Font.Design? = nil) -> HAFont {
        HAFont(size: .fixed(size), weight: weight, design: design)
    }

    public static func system(
        _ style: Font.TextStyle,
        design: Font.Design? = nil,
        weight: Font.Weight? = nil
    ) -> HAFont {
        HAFont(size: .style(style), weight: weight, design: design)
    }

    public func weight(_ weight: Font.Weight) -> HAFont {
        with { $0.weight = weight }
    }

    public func bold() -> HAFont {
        with { $0.isBold = true }
    }

    public func italic() -> HAFont {
        with { $0.isItalic = true }
    }

    /// Code: `--ha-font-family-code` under a theme.
    public func monospaced() -> HAFont {
        with { $0.isMonospaced = true }
    }

    public func monospacedDigit() -> HAFont {
        with { $0.hasMonospacedDigits = true }
    }

    private func with(_ change: (inout HAFont) -> Void) -> HAFont {
        var font = self
        change(&font)
        return font
    }

    /// The font without a theme.
    public var font: Font {
        var font: Font = switch size {
        case let .style(style):
            design == nil ? Self.font(of: style) : .system(style, design: design)
        case let .fixed(size):
            .system(size: size, weight: weight, design: design)
        }
        if case .style = size, let weight {
            font = font.weight(weight)
        }
        return finished(font)
    }

    /// The font under a theme.
    ///
    /// - Parameter dynamicTypeSize: the text size of where it is drawn. The theme's sizes multiply
    ///   what the device's text size makes of a text style.
    func font(in typography: HAThemeTypography?, dynamicTypeSize: DynamicTypeSize) -> Font {
        #if os(watchOS)
        return font
        #else
        guard let typography else {
            return font
        }
        let isCode = isMonospaced || design == .monospaced
        let family = isCode ? typography.code : role == .cardHeader ? typography.cardHeader : typography.body
        let factor = role.map(typography.factor) ?? typography.factor(token)
        let themedWeight = role.flatMap(typography.weight) ?? typography.weight(currentWeight)
        guard family != nil || factor != 1 else {
            return themedWeight.map(font.weight) ?? font
        }

        let points = points(at: dynamicTypeSize) * factor
        var themed: Font = switch family {
        case let .installed(name): .custom(name, fixedSize: points)
        case let .systemDesign(design): .system(size: points, design: design)
        case .system, nil: .system(size: points, design: isCode ? .monospaced : design)
        }
        themed = themed.weight(themedWeight ?? currentWeight)
        if isItalic {
            themed = themed.italic()
        }
        return hasMonospacedDigits ? themed.monospacedDigit() : themed
        #endif
    }

    #if !os(watchOS)
    /// Its size in points at a text size of the device's, before the theme's factor.
    func points(at dynamicTypeSize: DynamicTypeSize) -> CGFloat {
        switch size {
        case let .fixed(size):
            return size
        case let .style(style):
            let traits = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(dynamicTypeSize))
            return UIFont.preferredFont(forTextStyle: Self.uiStyle(of: style), compatibleWith: traits).pointSize
        }
    }

    private var token: HAFontSizeToken {
        switch size {
        case let .style(style): HAFontSizeToken(style: style)
        case let .fixed(size): HAFontSizeToken(size: size)
        }
    }

    private static func uiStyle(of style: Font.TextStyle) -> UIFont.TextStyle {
        switch style {
        case .largeTitle: .largeTitle
        case .title: .title1
        case .title2: .title2
        case .title3: .title3
        case .headline: .headline
        case .subheadline: .subheadline
        case .callout: .callout
        case .footnote: .footnote
        case .caption: .caption1
        case .caption2: .caption2
        default: .body
        }
    }
    #endif

    private var currentWeight: Font.Weight {
        if isBold {
            return .bold
        }
        return weight ?? (size == .style(.headline) ? .semibold : .regular)
    }

    private func finished(_ font: Font) -> Font {
        var font = font
        if isMonospaced {
            font = font.monospaced()
        }
        if hasMonospacedDigits {
            font = font.monospacedDigit()
        }
        if isBold {
            font = font.bold()
        }
        return isItalic ? font.italic() : font
    }

    private static func font(of style: Font.TextStyle) -> Font {
        switch style {
        case .largeTitle: .largeTitle
        case .title: .title
        case .title2: .title2
        case .title3: .title3
        case .headline: .headline
        case .subheadline: .subheadline
        case .callout: .callout
        case .footnote: .footnote
        case .caption: .caption
        case .caption2: .caption2
        default: .body
        }
    }
}
