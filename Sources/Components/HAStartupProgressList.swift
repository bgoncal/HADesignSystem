#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// A titled list of integrations from a server's startup: the ones being set up now or the slowest,
/// each with how long it took, or the ones that failed, each with a mark. The SwiftUI counterpart of
/// a heading and its `ha-list-base` in the frontend's `dialog-startup-progress`.
public struct HAStartupProgressList<Icon: View>: View {
    private let title: String
    private let items: [HAStartupProgressItem]
    private let icon: (HAStartupProgressItem) -> Icon

    /// `--mdc-icon-size` of the `ha-domain-icon` leading a row, for whoever draws it.
    public static var iconSize: CGFloat { 24 }

    /// - Parameter icon: The integration's icon, which leads its row.
    public init(
        title: String,
        items: [HAStartupProgressItem],
        @ViewBuilder icon: @escaping (HAStartupProgressItem) -> Icon
    ) {
        self.title = title
        self.items = items
        self.icon = icon
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: .zero) {
            Text(title)
                // `--ha-font-size-m` at medium weight.
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color(uiColor: .label))
                .accessibilityAddTraits(.isHeader)
            ForEach(items) { item in
                HAListItemBase(headline: item.name) {
                    icon(item)
                } end: {
                    if let duration = item.duration {
                        Text(duration)
                            // `--ha-font-size-s`.
                            .font(.system(size: 12))
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    } else {
                        MaterialDesignIconsImage(icon: .alertCircleIcon, size: 24)
                            .foregroundStyle(Color.haErrorColor)
                            .accessibilityHidden(true)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAStartupProgressList(
            title: "Setting up now",
            items: [
                HAStartupProgressItem(id: "zwave_js", name: "Z-Wave", duration: "8.5 s"),
                HAStartupProgressItem(id: "hue", name: "Philips Hue", duration: "2.1 s"),
            ]
        ) { _ in
            MaterialDesignIconsImage(icon: .puzzleIcon, size: 24)
        }
        HAStartupProgressList(
            title: "Failed to set up",
            items: [HAStartupProgressItem(id: "matter", name: "Matter")]
        ) { _ in
            MaterialDesignIconsImage(icon: .puzzleIcon, size: 24)
        }
    }
    .padding()
}

extension HAStartupProgressList: FrontendComponent {
    public static var frontendComponentName: String { "dialog-startup-progress" }
    public static var frontendComponentVersion: String { "2026-12-21" }
}

#endif
