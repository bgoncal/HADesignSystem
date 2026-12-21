@testable import HADesignSystemKit
import Testing

/// How a legend folds, against the frontend's `fitInRows` for the same widths.
struct HALegendFitTests {
    @Test func everythingThatFitsIsShown() {
        #expect(HALegendFit.fit(widths: [50, 50, 50], moreWidth: 40, rowWidth: 400, gap: 12, maxRows: 2) == 3)
    }

    @Test func theLastRowKeepsRoomForMore() {
        // One item a row: the second row shares its room with "More".
        let fit = HALegendFit.fit(widths: [300, 300, 300, 300], moreWidth: 80, rowWidth: 400, gap: 12, maxRows: 2)
        #expect(fit == 2)
        let wider = HALegendFit.fit(widths: [200, 100, 200, 100, 200], moreWidth: 60, rowWidth: 400, gap: 12, maxRows: 2)
        #expect(wider == 4)
    }

    @Test func aNarrowLegendTakesThreeRows() {
        #expect(HALegendFit.maxRows(forWidth: 338) == 3)
        #expect(HALegendFit.maxRows(forWidth: 600) == 2)
    }
}
