#if !os(watchOS)
import SwiftUI

/// Where a server's startup is: the step it is in, under it what is set up so far, and a bar that
/// fills while the share is known and sweeps while it is not. The SwiftUI counterpart of the
/// `.status` block of the frontend's `dialog-startup-progress`.
public struct HAStartupProgressStatus: View {
    private let phase: String
    private let detail: String
    private let value: Double?

    /// - Parameters:
    ///   - phase: The step the startup is in, in words.
    ///   - detail: What is set up so far and for how long the server has been starting.
    ///   - value: The share of the integrations that are set up, `0...1`; `nil` when it says
    ///     nothing about how far the startup is.
    public init(phase: String, detail: String, value: Double?) {
        self.phase = phase
        self.detail = detail
        self.value = value
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            Text(phase)
                // `--ha-font-size-m` at medium weight.
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color(uiColor: .label))
            Text(detail)
                // `--ha-font-size-s`.
                .font(.system(size: 12))
                .monospacedDigit()
                .foregroundStyle(.secondary)
            HAProgressBar(value: value, label: phase)
                .padding(.top, DesignSystem.Spaces.half)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.three) {
        HAStartupProgressStatus(
            phase: "Setting up integrations",
            detail: "10 of 40 integrations set up · Starting for 12 s",
            value: 0.25
        )
        HAStartupProgressStatus(
            phase: "Finishing integration setup",
            detail: "40 of 40 integrations set up · Starting for 31 s",
            value: nil
        )
        .environment(\.haProgressBarFixedPhase, 0.3)
    }
    .padding()
}

extension HAStartupProgressStatus: FrontendComponent {
    public static var frontendComponentName: String { "dialog-startup-progress" }
    public static var frontendComponentVersion: String { "2026-12-21" }
}

#endif
