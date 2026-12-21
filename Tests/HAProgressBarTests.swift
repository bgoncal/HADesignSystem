#if os(iOS)
@testable import HADesignSystemKit
import Testing

/// Where the indicator of a bar waiting on work of unknown length is through its sweep, as the
/// frontend's `wa-progress-indeterminate` moves it.
struct HAProgressBarTests {
    @Test func theIndicatorStartsJustOutOfSightBeforeTheTrack() {
        #expect(HAProgressBar.indeterminateOffset(phase: 0) == -0.5)
    }

    @Test func itIsMidwayAcrossHalfwayThroughItsMove() {
        // Half of the three quarters of a sweep it moves for: the indicator, half the track
        // wide, sits in the middle of it.
        #expect(abs(HAProgressBar.indeterminateOffset(phase: 0.375) - 0.25) < 0.0001)
    }

    @Test func itHasLeftTheTrackThreeQuartersThroughAndWaitsThere() {
        #expect(abs(HAProgressBar.indeterminateOffset(phase: 0.75) - 1) < 0.0001)
        #expect(abs(HAProgressBar.indeterminateOffset(phase: 0.9) - 1) < 0.0001)
        #expect(abs(HAProgressBar.indeterminateOffset(phase: 1) - 1) < 0.0001)
    }

    @Test func itEasesInAndOut() {
        let early = HAProgressBar.indeterminateOffset(phase: 0.075) - HAProgressBar.indeterminateOffset(phase: 0)
        let middle = HAProgressBar.indeterminateOffset(phase: 0.4125) - HAProgressBar
            .indeterminateOffset(phase: 0.3375)
        #expect(early < middle)
    }

    @Test func aPhaseOutOfRangeIsHeldAtTheEnds() {
        #expect(HAProgressBar.indeterminateOffset(phase: -1) == -0.5)
        #expect(abs(HAProgressBar.indeterminateOffset(phase: 3) - 1) < 0.0001)
    }
}
#endif
