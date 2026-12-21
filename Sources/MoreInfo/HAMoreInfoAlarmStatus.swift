#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// What an alarm's more-info dialog shows in place of its modes while it is triggered, arming or
/// pending: its icon, large, in a circle of its colour that pulses once a second. The SwiftUI
/// counterpart of the `.status` block of the frontend's `more-info-alarm_control_panel`.
public struct HAMoreInfoAlarmStatus: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isDimmed = false

    private let icon: MaterialDesignIcons
    private let color: Color
    private let label: String
    private let isPulsing: Bool

    /// `.status .icon { width: 144px; height: 144px; --mdc-icon-size: 80px }`.
    private static let size: CGFloat = 144
    private static let iconSize: CGFloat = 80

    /// - Parameters:
    ///   - label: What VoiceOver reads: the alarm's state.
    ///   - isPulsing: Whether it pulses; still for a picture of it.
    public init(icon: MaterialDesignIcons, color: Color, label: String, isPulsing: Bool = true) {
        self.icon = icon
        self.color = color
        self.label = label
        self.isPulsing = isPulsing
    }

    public var body: some View {
        ZStack {
            // `::before { background-color: var(--icon-color); opacity: 0.2 }`
            Circle()
                .fill(color.opacity(0.2))
            MaterialDesignIconsImage(icon: icon, size: Self.iconSize)
                .foregroundStyle(color)
        }
        .frame(width: Self.size, height: Self.size)
        // `animation: pulse 1s infinite`: out and back in a second.
        .opacity(isDimmed ? 0 : 1)
        .onAppear {
            guard isPulsing, !reduceMotion else {
                return
            }
            withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                isDimmed = true
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }
}

#Preview {
    HAMoreInfoAlarmStatus(icon: .bellRingIcon, color: .red, label: "Triggered")
        .padding()
}

extension HAMoreInfoAlarmStatus: FrontendComponent {
    public static var frontendComponentName: String { "more-info-alarm_control_panel" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
