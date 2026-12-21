@testable import HADesignSystemKit
import Testing

/// The value axis of a chart, against what the frontend's charts draw for the same readings.
struct HAValueAxisTests {
    @Test func aFlatLineSitsInTheMiddleOfItsAxis() {
        let volume = HAValueAxis(values: [42, 42])
        #expect(volume.marks == [20, 30, 40, 50, 60, 70])
        let temperature = HAValueAxis(values: [15.6])
        #expect(temperature.marks == [6, 9, 12, 15, 18, 21, 24])
    }

    @Test func readingsGetRoundBoundsAroundThem() {
        let axis = HAValueAxis(values: [18.2, 19.4, 22.3, 20.1])
        #expect(axis.lowerBound == 18)
        #expect(axis.upperBound == 23)
        #expect(axis.step == 1)
    }

    @Test func nothingAndZeroStillMakeAnAxis() {
        #expect(HAValueAxis(values: []).marks.count == 6)
        #expect(HAValueAxis(values: [0, 0]).upperBound == 1)
    }

    @Test(arguments: [(0.12, 0.1), (0.2, 0.2), (3.12, 3.0), (4.5, 5.0), (8.4, 10.0), (260.0, 300.0)])
    func aRoughStepIsRounded(rough: Double, expected: Double) {
        #expect(abs(HAValueAxis.roundStep(rough) - expected) < 1e-9)
    }

    @Test func aConfiguredBoundIsKeptUnlessTheReadingsAreFittedPastIt() {
        let bounded = HAValueAxis(values: [18, 22.3], minimum: 10, maximum: 20)
        #expect(bounded.lowerBound == 10)
        #expect(bounded.upperBound == 20)
        #expect(bounded.marks == [10, 12, 14, 16, 18, 20])
        let fitted = HAValueAxis(values: [18, 22.3], minimum: 10, maximum: 20, fitsValues: true)
        #expect(fitted.upperBound == 23)
        #expect(fitted.lowerBound == 10)
    }

    @Test func aLogarithmicAxisMarksPowersOfTenAndStaysOverZero() {
        let axis = HAValueAxis(values: [0, 5, 2000], minimum: nil, maximum: nil, isLogarithmic: true)
        #expect(axis.lowerBound > 0)
        #expect(axis.marks.contains(10))
        #expect(axis.marks.contains(1000))
    }

    /// Readings apart only in their last digits draw as a flat line, not an axis of tiny steps.
    @Test func nearlyFlatReadingsAreAFlatLine() {
        let axis = HAValueAxis(values: [15.6, 15.600000001])
        #expect(axis.lowerBound < 15.6 && axis.upperBound > 15.6)
        #expect(axis.step >= 1)
    }

    /// The marks are written with as many decimals as the step needs.
    @Test func marksHaveTheDecimalsTheirStepNeeds() {
        #expect(HAValueAxis(values: [0, 100]).fractionDigits == 0)
        #expect(HAValueAxis(values: [15.6, 16.1]).fractionDigits == 1)
        #expect(HAValueAxis(values: [15.60, 15.62]).fractionDigits >= 2)
    }
}
