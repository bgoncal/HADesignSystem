import SwiftUI

private struct HAProgressBarFixedPhaseKey: EnvironmentKey {
    static let defaultValue: Double? = nil
}

public extension EnvironmentValues {
    /// Freezes the ``HAProgressBar``s below it that wait on work of unknown length at one point of
    /// their sweep, `0...1` through it. Previews and snapshot tests set it so every render draws the
    /// bar in the same place; an app leaves it `nil` and the bar moves.
    var haProgressBarFixedPhase: Double? {
        get { self[HAProgressBarFixedPhaseKey.self] }
        set { self[HAProgressBarFixedPhaseKey.self] = newValue }
    }
}
