#if os(iOS)
import UIKit
import UIKit.UIGestureRecognizerSubclass

/// Tells when a touch goes down anywhere in the view it is on, and takes no part in what the
/// touch does: it fails at once, cancels nothing, delays nothing, and neither prevents another
/// recognizer nor is prevented by one.
///
/// It is how the haptics are readied before the tap they answer ends
/// (``HADesignSystemEnvironment/prepareHaptics``).
final class HAHapticTouchDownRecognizer: UIGestureRecognizer {
    private let onTouchDown: () -> Void

    init(onTouchDown: @escaping () -> Void) {
        self.onTouchDown = onTouchDown
        super.init(target: nil, action: nil)
        cancelsTouchesInView = false
        delaysTouchesBegan = false
        delaysTouchesEnded = false
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        onTouchDown()
        state = .failed
    }

    override func canPrevent(_ preventedGestureRecognizer: UIGestureRecognizer) -> Bool {
        false
    }

    override func canBePrevented(by preventingGestureRecognizer: UIGestureRecognizer) -> Bool {
        false
    }
}
#endif
