import SwiftUI

/// Ends the wait of an `HAOptimisticState`: when the entity confirms the choice, or when it has
/// had its time.
struct HAOptimisticStateModifier: ViewModifier {
    @Binding var state: HAOptimisticState
    let reported: Bool

    func body(content: Content) -> some View {
        content
            .onChange(of: reported) { state.confirm(reported: $0) }
            .task(id: state.choices) {
                guard state.pending != nil else { return }
                do {
                    try await Task.sleep(for: HAOptimisticState.holdTime)
                } catch {
                    // Another choice was made, or the switch went away.
                    return
                }
                withAnimation(DesignSystem.Animation.easeInOutFaster) { state.expire() }
            }
    }
}
