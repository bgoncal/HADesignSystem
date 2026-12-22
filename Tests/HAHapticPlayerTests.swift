#if os(iOS)
@testable import HADesignSystemKit
import Testing
import UIKit

/// The haptics are played with generators that are kept, so that they can be readied before the
/// tap they answer: one made for each haptic starts the Taptic Engine cold.
@MainActor
struct HAHapticPlayerTests {
    @Test func eachHapticIsPlayedWithTheSameGeneratorEveryTime() {
        for haptic in HAHaptic.allCases {
            let first = HAHapticPlayer.generator(for: haptic)
            HAHapticPlayer.play(haptic)
            #expect(HAHapticPlayer.generator(for: haptic) === first, "\(haptic)")
        }
    }

    @Test func eachKindOfFeedbackHasItsGenerator() {
        #expect(HAHapticPlayer.generator(for: .tap) is UIImpactFeedbackGenerator)
        #expect(HAHapticPlayer.generator(for: .tap) === HAHapticPlayer.generator(for: .toggle))
        #expect(HAHapticPlayer.generator(for: .limit) is UIImpactFeedbackGenerator)
        #expect(HAHapticPlayer.generator(for: .limit) !== HAHapticPlayer.generator(for: .tap))
        #expect(HAHapticPlayer.generator(for: .step) is UISelectionFeedbackGenerator)
        #expect(HAHapticPlayer.generator(for: .success) is UINotificationFeedbackGenerator)
        #expect(HAHapticPlayer.generator(for: .failure) === HAHapticPlayer.generator(for: .success))
        #expect(HAHapticPlayer.generator(for: .warning) === HAHapticPlayer.generator(for: .success))
    }

    @Test func playingAndPreparingDoNotNeedAnEngine() {
        HAHapticPlayer.prepare()
        for haptic in HAHaptic.allCases {
            HAHapticPlayer.play(haptic)
        }
    }

    @Test func aTouchGoingDownIsToldOnceAndTheRecognizerStandsAside() {
        var touches = 0
        let recognizer = HAHapticTouchDownRecognizer { touches += 1 }

        recognizer.touchesBegan([], with: UIEvent())

        #expect(touches == 1)
        #expect(!recognizer.cancelsTouchesInView)
        #expect(!recognizer.delaysTouchesBegan)
        #expect(!recognizer.delaysTouchesEnded)
        let other = UITapGestureRecognizer()
        #expect(!recognizer.canPrevent(other))
        #expect(!recognizer.canBePrevented(by: other))
    }

    @Test func aWindowGetsOneRecognizerHoweverManyViewsAskForIt() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        #expect(!HAHapticWarmUpView.isInstalled(on: window))

        window.addSubview(HAHapticWarmUpView())
        window.addSubview(HAHapticWarmUpView())

        #expect(HAHapticWarmUpView.isInstalled(on: window))
        #expect(window.gestureRecognizers?.filter { $0 is HAHapticTouchDownRecognizer }.count == 1)
    }

    @Test func aTouchGoingDownReadiesTheHaptics() {
        let before = HADesignSystemEnvironment.current.prepareHaptics
        defer { HADesignSystemEnvironment.current.prepareHaptics = before }
        var prepared = 0
        HADesignSystemEnvironment.current.prepareHaptics = { prepared += 1 }
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        window.addSubview(HAHapticWarmUpView())

        let recognizer = window.gestureRecognizers?.compactMap { $0 as? HAHapticTouchDownRecognizer }.first
        recognizer?.touchesBegan([], with: UIEvent())

        #expect(prepared == 1)
    }
}
#endif
