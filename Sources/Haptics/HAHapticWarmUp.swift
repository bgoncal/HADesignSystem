#if os(iOS)
import SwiftUI

/// Readies the haptics whenever a touch goes down in the window this is drawn in. Put behind a
/// screen with `haPreparesHapticsOnTouch()`.
struct HAHapticWarmUp: UIViewRepresentable {
    func makeUIView(context: Context) -> HAHapticWarmUpView {
        HAHapticWarmUpView()
    }

    func updateUIView(_ uiView: HAHapticWarmUpView, context: Context) {}
}

#Preview {
    Button("Tap") {
        HADesignSystemEnvironment.current.playHaptic(.tap)
    }
    .background(HAHapticWarmUp())
}
#endif
