import Foundation

/// The side someone just moved a switch to, shown until the entity reports it.
///
/// A switch only learns that it worked once the server sends the new state. Until then it would
/// fall back to the old side and move a second time when the state arrives.
struct HAOptimisticState: Equatable {
    /// How long a choice stands without the entity confirming it. After that the call failed, or
    /// the entity did something else, and the switch goes back to what is reported.
    static let holdTime: Duration = .seconds(5)

    /// The side waiting to be confirmed.
    private(set) var pending: Bool?
    /// Tells one choice from the next, so that each is given its own time.
    private(set) var choices = 0

    /// The side to show while `reported` is what the entity says.
    func shown(reported: Bool) -> Bool {
        pending ?? reported
    }

    mutating func choose(_ isOn: Bool) {
        pending = isOn
        choices += 1
    }

    /// The entity changed. A report of the other side is the answer to an earlier choice, when
    /// someone changes their mind quickly, and does not move the switch.
    mutating func confirm(reported: Bool) {
        if pending == reported {
            pending = nil
        }
    }

    /// Goes back to what the entity reports.
    mutating func expire() {
        pending = nil
    }
}
