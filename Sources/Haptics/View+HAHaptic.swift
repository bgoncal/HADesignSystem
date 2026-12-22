import SwiftUI

public extension View {
    /// Plays a haptic when the view is tapped, beside whatever the tap does: for a button whose
    /// action is someone else's closure. It goes on the button itself: on a button's label it
    /// would take the tap away from the button.
    func haHapticOnTap(_ haptic: HAHaptic = .tap) -> some View {
        simultaneousGesture(TapGesture().onEnded {
            HADesignSystemEnvironment.current.playHaptic(haptic)
        })
    }

    /// Readies the haptics whenever a touch goes down in the window this view is in, sheets over
    /// it included, so that the haptic a tap is answered with is felt as the tap ends rather than
    /// a moment later. Once for a window is enough: on the root of what an app draws.
    func haPreparesHapticsOnTouch() -> some View {
        #if os(iOS)
        background(HAHapticWarmUp())
        #else
        self
        #endif
    }
}
