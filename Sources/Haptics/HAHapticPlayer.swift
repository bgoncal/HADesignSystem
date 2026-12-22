#if os(iOS)
import UIKit

/// Plays a haptic with the system's feedback generators: what the design system does on its own,
/// before an app hands ``HADesignSystemEnvironment`` a player of its own.
///
/// The generators are kept, and readied again after each haptic and whenever a touch goes down
/// (``prepare()``). One made for a single haptic and never readied starts the Taptic Engine cold,
/// and the haptic then comes a moment after the tap it answers.
@MainActor
enum HAHapticPlayer {
    private static let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private static let rigidImpact = UIImpactFeedbackGenerator(style: .rigid)
    private static let selection = UISelectionFeedbackGenerator()
    private static let notification = UINotificationFeedbackGenerator()

    /// Called from the main thread, where every control's gesture runs.
    nonisolated static func play(_ haptic: HAHaptic) {
        MainActor.assumeIsolated {
            playOnMain(haptic)
        }
    }

    /// Readies what a tap is felt with, so that it is felt as the tap ends. Called from the main
    /// thread when a touch goes down; the system lets the engine rest again by itself a moment later.
    nonisolated static func prepare() {
        MainActor.assumeIsolated {
            lightImpact.prepare()
            notification.prepare()
        }
    }

    /// The generator a haptic is played with: one for each kind of feedback, kept between haptics.
    static func generator(for haptic: HAHaptic) -> UIFeedbackGenerator {
        switch haptic {
        case .tap, .toggle: lightImpact
        case .step: selection
        case .limit: rigidImpact
        case .success, .failure, .warning: notification
        }
    }

    private static func playOnMain(_ haptic: HAHaptic) {
        switch haptic {
        case .tap, .toggle:
            lightImpact.impactOccurred()
        case .step:
            selection.selectionChanged()
        case .limit:
            rigidImpact.impactOccurred()
        case .success:
            notification.notificationOccurred(.success)
        case .failure:
            notification.notificationOccurred(.error)
        case .warning:
            notification.notificationOccurred(.warning)
        }
        // Ready for the next one: a second tap, or the next step of a slider.
        generator(for: haptic).prepare()
    }
}
#endif
