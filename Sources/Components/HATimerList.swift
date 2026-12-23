#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// The timers of a timer list: what is left of each in large figures over its name and a thin bar,
/// with a minute to add, pause or resume and cancel at its end, and a button to add a timer on top.
/// The SwiftUI counterpart of the frontend's `ha-timer-list`.
public struct HATimerList: View {
    @Environment(\.haTextColors) private var textColors

    private let items: [HATimerListItem]?
    private let emptyText: String
    private let labels: HATimerListLabels
    private let isDisabled: Bool
    private let onCreate: (() -> Void)?

    /// - Parameters:
    ///   - items: The timers, `nil` while they load.
    ///   - emptyText: What is written when there are none ("No active timers"), or why there are
    ///     none to show ("Unavailable").
    ///   - onCreate: Adds a timer; `nil` hides the button.
    public init(
        items: [HATimerListItem]?,
        emptyText: String,
        labels: HATimerListLabels = HATimerListLabels(),
        isDisabled: Bool = false,
        onCreate: (() -> Void)? = nil
    ) {
        self.items = items
        self.emptyText = emptyText
        self.labels = labels
        self.isDisabled = isDisabled
        self.onCreate = onCreate
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            if let onCreate {
                // `.create`: filled, the list's width.
                Button(action: onCreate) {
                    Label {
                        Text(labels.addTimer)
                    } icon: {
                        MaterialDesignIconsImage(icon: .plusIcon, size: 20)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primaryButton)
                .disabled(isDisabled)
            }
            if isDisabled || items?.isEmpty == true {
                // `.empty`: centred, `--ha-space-4` above and below.
                Text(emptyText)
                    .font(DesignSystem.Font.body)
                    .haSecondaryText()
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, DesignSystem.Spaces.two)
            } else if let items {
                ForEach(items) { item in
                    row(item)
                }
            }
        }
    }

    private func row(_ item: HATimerListItem) -> some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            HStack(spacing: .zero) {
                VStack(alignment: .leading, spacing: .zero) {
                    Text(item.remaining)
                        .font(.system(size: 24).monospacedDigit())
                        .foregroundStyle(
                            item.state == .finished ? Color.haErrorColor
                                : item.state == .paused ? textColors.secondary : textColors.primary
                        )
                    Text(item.name)
                        .font(DesignSystem.Font.body)
                        .haSecondaryText()
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if let onAddMinute = item.onAddMinute {
                    Button(action: onAddMinute) {
                        Text(labels.addMinuteShort)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(Color.haPrimary)
                            .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
                            .frame(height: 32)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(labels.addMinute))
                }
                if let onTogglePause = item.onTogglePause {
                    iconButton(
                        item.state == .paused ? .playIcon : .pauseIcon,
                        label: item.state == .paused ? labels.resume : labels.pause,
                        action: onTogglePause
                    )
                }
                if let onClose = item.onClose {
                    iconButton(
                        .closeIcon,
                        label: item.state == .finished ? labels.remove : labels.cancel,
                        action: onClose
                    )
                }
            }
            HAProgressBar(value: item.fraction, height: 4)
        }
        .accessibilityElement(children: .contain)
    }

    private func iconButton(_ icon: MaterialDesignIcons, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            MaterialDesignIconsImage(icon: icon, size: 24)
                .foregroundStyle(Color.haOnNeutralQuiet)
                .frame(width: 48, height: 48)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(label))
    }
}

#Preview {
    HACard(header: "Kitchen timers") {
        HATimerList(
            items: [
                HATimerListItem(
                    id: "1",
                    remaining: "0:00",
                    name: "Eggs (finished)",
                    fraction: 0,
                    state: .finished,
                    onClose: {}
                ),
                HATimerListItem(
                    id: "2",
                    remaining: "9:53",
                    name: "Pasta",
                    fraction: 0.82,
                    state: .running,
                    onAddMinute: {},
                    onTogglePause: {},
                    onClose: {}
                ),
                HATimerListItem(id: "3", remaining: "1:02:05", name: "Bread (paused)", fraction: 0.5, state: .paused),
            ],
            emptyText: "No active timers",
            onCreate: {}
        )
        .padding(DesignSystem.Spaces.two)
    }
    .padding()
}

extension HATimerList: FrontendComponent {
    public static var frontendComponentName: String { "ha-timer-list" }
    public static var frontendComponentVersion: String { "2026-12-21" }
}

#endif
