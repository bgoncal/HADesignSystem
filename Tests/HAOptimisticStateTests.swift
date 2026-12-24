@testable import HADesignSystemKit
import Testing

/// A switch stays where it was put while the entity has not answered yet.
struct HAOptimisticStateTests {
    @Test(arguments: [true, false]) func showsWhatIsReportedWithoutAChoice(reported: Bool) {
        #expect(HAOptimisticState().shown(reported: reported) == reported)
    }

    @Test(arguments: [true, false]) func aChoiceShowsBeforeItIsReported(choice: Bool) {
        var state = HAOptimisticState()
        state.choose(choice)
        #expect(state.shown(reported: !choice) == choice)
    }

    @Test func aConfirmedChoiceFollowsTheEntityAgain() {
        var state = HAOptimisticState()
        state.choose(true)
        state.confirm(reported: true)
        #expect(state.pending == nil)
        #expect(state.shown(reported: false) == false)
    }

    @Test func theAnswerToAnEarlierChoiceDoesNotMoveTheSwitch() {
        var state = HAOptimisticState()
        state.choose(true)
        state.choose(false)
        state.confirm(reported: true)
        #expect(state.shown(reported: true) == false)
        state.confirm(reported: false)
        #expect(state.pending == nil)
    }

    @Test func anUnconfirmedChoiceGoesBack() {
        var state = HAOptimisticState()
        state.choose(true)
        state.expire()
        #expect(state.shown(reported: false) == false)
    }

    @Test func eachChoiceGetsItsOwnTime() {
        var state = HAOptimisticState()
        state.choose(true)
        let first = state.choices
        state.choose(true)
        #expect(state.choices != first)
    }
}
