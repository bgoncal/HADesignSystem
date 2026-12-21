#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// A row that only says something: what leads it, a headline with an optional line under it, and
/// what ends it. The SwiftUI counterpart of the frontend's `ha-list-item-base`, the row of a plain
/// list (`ha-list-base`).
///
/// It paints no background and keeps the frontend's own padding, so it stands on whatever it is put
/// on. The rows of a framed ``HAGroupedList`` are ``HAListItemValue`` and ``HAListItemButton``,
/// which paint theirs.
public struct HAListItemBase<Content: View, Start: View, End: View>: View {
    private let isDisabled: Bool
    private let content: Content
    private let start: Start
    private let end: End

    /// - Parameters:
    ///   - isDisabled: Dims the row, as the frontend's `disabled` does.
    ///   - content: What the row says, in place of a headline and a supporting text.
    ///   - start: What leads the row, usually an icon.
    ///   - end: What ends it: a value, a mark.
    public init(
        isDisabled: Bool = false,
        @ViewBuilder content: () -> Content,
        @ViewBuilder start: () -> Start,
        @ViewBuilder end: () -> End
    ) {
        self.isDisabled = isDisabled
        self.content = content()
        self.start = start()
        self.end = end()
    }

    /// `--ha-row-item-min-height`.
    static var minHeight: CGFloat { 48 }

    public var body: some View {
        // `--ha-row-item-gap` and `--ha-row-item-padding-inline` are `--ha-space-4`,
        // `--ha-row-item-padding-block` is `--ha-space-3`.
        HStack(spacing: DesignSystem.Spaces.two) {
            start
            content
                .frame(maxWidth: .infinity, alignment: .leading)
            end
        }
        .font(.system(size: 14))
        .foregroundStyle(Color(uiColor: .label))
        .padding(.vertical, DesignSystem.Spaces.oneAndHalf)
        .padding(.horizontal, DesignSystem.Spaces.two)
        .frame(maxWidth: .infinity, minHeight: Self.minHeight)
        .opacity(isDisabled ? 0.5 : 1)
        .accessibilityElement(children: .combine)
    }
}

public extension HAListItemBase where Content == HAListItemText {
    /// A row with a headline, between whatever leads and ends it.
    init(
        headline: String,
        supportingText: String? = nil,
        isDisabled: Bool = false,
        @ViewBuilder start: () -> Start,
        @ViewBuilder end: () -> End
    ) {
        self.init(isDisabled: isDisabled) {
            HAListItemText(headline: headline, supportingText: supportingText)
        } start: {
            start()
        } end: {
            end()
        }
    }
}

public extension HAListItemBase where Content == HAListItemText, Start == HAListItemIcon, End == HAListItemIcon {
    /// A row with a headline, with an icon either side of it when it has them.
    init(
        headline: String,
        supportingText: String? = nil,
        icon: MaterialDesignIcons? = nil,
        endIcon: MaterialDesignIcons? = nil,
        isDisabled: Bool = false
    ) {
        self.init(headline: headline, supportingText: supportingText, isDisabled: isDisabled) {
            HAListItemIcon(icon: icon)
        } end: {
            HAListItemIcon(icon: endIcon)
        }
    }
}

#Preview {
    VStack(spacing: .zero) {
        HAListItemBase(headline: "Z-Wave", icon: .zWaveIcon)
        HAListItemBase(headline: "Philips Hue", supportingText: "2 devices", icon: .lightbulbGroupIcon)
        HAListItemBase(headline: "Matter", icon: .puzzleIcon, endIcon: .alertCircleIcon)
        HAListItemBase(headline: "Met.no", icon: .weatherPartlyCloudyIcon, isDisabled: true)
    }
}

extension HAListItemBase: FrontendComponent {
    public static var frontendComponentName: String { "ha-list-item-base" }
    public static var frontendComponentVersion: String { "2026-12-21" }
}

#endif
