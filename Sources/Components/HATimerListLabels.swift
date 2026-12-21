import Foundation

/// The words of an ``HATimerList``'s buttons, in English unless the caller hands its own:
/// `ui.components.timer-list` of the frontend.
public struct HATimerListLabels: Sendable {
    public var addTimer: String
    public var addMinute: String
    public var addMinuteShort: String
    public var pause: String
    public var resume: String
    public var cancel: String
    public var remove: String

    public init(
        addTimer: String = "Add timer",
        addMinute: String = "Add 1 minute",
        addMinuteShort: String = "+1:00",
        pause: String = "Pause",
        resume: String = "Resume",
        cancel: String = "Cancel",
        remove: String = "Remove"
    ) {
        self.addTimer = addTimer
        self.addMinute = addMinute
        self.addMinuteShort = addMinuteShort
        self.pause = pause
        self.resume = resume
        self.cancel = cancel
        self.remove = remove
    }
}

extension HATimerListLabels: FrontendComponent {
    public static var frontendComponentName: String { "ha-timer-list" }
    public static var frontendComponentVersion: String { "2026-12-21" }
}
