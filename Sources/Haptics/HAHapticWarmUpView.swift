#if os(iOS)
import UIKit

/// An invisible view that puts a ``HAHapticTouchDownRecognizer`` on the window it is in, once for
/// the window however many of these views it holds: a sheet is presented in the same window, so
/// what is tapped in one readies the haptics too.
final class HAHapticWarmUpView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        isHidden = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard let window, !Self.isInstalled(on: window) else { return }
        window.addGestureRecognizer(HAHapticTouchDownRecognizer {
            HADesignSystemEnvironment.current.prepareHaptics()
        })
    }

    /// Whether a view already carries the recognizer.
    static func isInstalled(on view: UIView) -> Bool {
        view.gestureRecognizers?.contains { $0 is HAHapticTouchDownRecognizer } == true
    }
}
#endif
