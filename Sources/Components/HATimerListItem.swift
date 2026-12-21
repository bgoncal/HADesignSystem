import Foundation

/// One timer of an ``HATimerList``, already written out, with what its buttons do.
///
/// Frontend counterpart: an `li` of `ha-timer-list`, for one `TimerListTimer`.
public struct HATimerListItem: Identifiable {
    public enum State: Sendable {
        case running
        case paused
        case finished
    }

    public let id: String
    /// What is left: "9:53".
    public let remaining: String
    /// Its name, already with "(paused)" or "(finished)" where it is.
    public let name: String
    /// What is left of it, `0...1`.
    public let fraction: Double
    public let state: State
    /// Adds a minute; `nil` hides the button.
    public let onAddMinute: (() -> Void)?
    /// Pauses it, or resumes it while paused; `nil` hides the button.
    public let onTogglePause: (() -> Void)?
    /// Cancels it, or removes it once finished; `nil` hides the button.
    public let onClose: (() -> Void)?

    public init(
        id: String,
        remaining: String,
        name: String,
        fraction: Double,
        state: State,
        onAddMinute: (() -> Void)? = nil,
        onTogglePause: (() -> Void)? = nil,
        onClose: (() -> Void)? = nil
    ) {
        self.id = id
        self.remaining = remaining
        self.name = name
        self.fraction = fraction
        self.state = state
        self.onAddMinute = onAddMinute
        self.onTogglePause = onTogglePause
        self.onClose = onClose
    }
}

extension HATimerListItem: FrontendComponent {
    public static var frontendComponentName: String { "ha-timer-list" }
    public static var frontendComponentVersion: String { "2026-12-21" }
}
