#if !os(watchOS)
import Foundation

/// The value axis of a chart: bounds a little wider than the readings, at round numbers, and a
/// mark at each round step between them.
///
/// Frontend counterpart: none of its own. The frontend's charts leave this to ECharts, whose
/// value scale does the same: about five steps, each 1, 2, 3 or 5 times a power of ten, and for
/// readings that never changed an axis from half the value to one and a half times it.
public struct HAValueAxis: Equatable {
    public let lowerBound: Double
    public let upperBound: Double
    public let step: Double
    /// Whether the axis counts in powers of ten: its marks are then the powers of ten between its
    /// bounds, and ``step`` is not used.
    public private(set) var isLogarithmic = false

    /// How many decimals the axis's marks need to be told apart: none for whole steps, up to four.
    public var fractionDigits: Int {
        guard !isLogarithmic, step > 0, step < 1 else {
            return 0
        }
        return Swift.min(4, Int((-log10(step)).rounded(.up)))
    }

    /// - Parameter values: The readings the axis has to hold.
    public init(values: [Double], approximateSteps: Int = 5) {
        var low = values.min() ?? 0
        var high = values.max() ?? 1
        // Readings that differ only in their last digits are a flat line too: an axis that tight
        // would count in steps too small to write.
        if high - low <= Swift.max(abs(low), abs(high)) * 1e-6 {
            high = low
        }
        if low == high {
            if low == 0 {
                high = 1
            } else {
                // A flat line sits in the middle of an axis as wide as its value.
                let half = abs(low) / 2
                low -= half
                high += half
            }
        }
        let step = Self.roundStep((high - low) / Double(Swift.max(approximateSteps, 1)))
        self.step = step
        self.lowerBound = (low / step).rounded(.down) * step
        self.upperBound = (high / step).rounded(.up) * step
    }

    /// An axis a chart's configuration bounds: the frontend's `min_y_axis`, `max_y_axis`,
    /// `fit_y_data` and `logarithmic_scale`, as its line charts apply them.
    ///
    /// - Parameters:
    ///   - minimum: Where the axis starts, in place of a round number under the readings.
    ///   - maximum: Where the axis ends, in place of a round number over them.
    ///   - fitsValues: Moves a bound out to the readings that cross it, rather than cutting them.
    ///   - isLogarithmic: Counts in powers of ten, a little wider than the readings, never down to
    ///     zero or under it.
    public init(
        values: [Double],
        minimum: Double?,
        maximum: Double?,
        fitsValues: Bool = false,
        isLogarithmic: Bool = false,
        approximateSteps: Int = 5
    ) {
        let natural = HAValueAxis(values: values, approximateSteps: approximateSteps)
        let low = values.min() ?? natural.lowerBound
        let high = values.max() ?? natural.upperBound
        var lower: Double
        var upper: Double
        if let minimum {
            lower = fitsValues ? Swift.min(Self.rounded(low, .down), minimum) : minimum
        } else if isLogarithmic {
            lower = Self.rounded(low > 0 ? low * 0.95 : low * 1.05, .down)
        } else {
            lower = natural.lowerBound
        }
        if let maximum {
            upper = fitsValues ? Swift.max(Self.rounded(high, .up), maximum) : maximum
        } else if isLogarithmic {
            upper = Self.rounded(high > 0 ? high * 1.05 : high * 0.95, .up)
        } else {
            upper = natural.upperBound
        }
        if isLogarithmic {
            // `log(0)` is minus infinity: the axis stops just over zero.
            lower = Swift.max(lower, Double.ulpOfOne)
        }
        if upper <= lower {
            upper = lower + 1
        }
        self.lowerBound = lower
        self.upperBound = upper
        self.step = Self.roundStep((upper - lower) / Double(Swift.max(approximateSteps, 1)))
        self.isLogarithmic = isLogarithmic
    }

    /// The frontend's `_roundYAxis`: a reading under one keeps its decimals.
    private static func rounded(_ value: Double, _ rule: FloatingPointRoundingRule) -> Double {
        abs(value) < 1 ? value : value.rounded(rule)
    }

    /// The values the axis marks, the bounds among them.
    public var marks: [Double] {
        if isLogarithmic {
            let first = Int(log10(lowerBound).rounded(.up))
            let last = Int(log10(upperBound).rounded(.down))
            return first <= last ? (first ... last).map { pow(10, Double($0)) } : [lowerBound, upperBound]
        }
        guard step > 0 else { return [] }
        if (lowerBound / step).rounded() * step != lowerBound || (upperBound / step).rounded() * step != upperBound {
            // Bounds the configuration set: the round steps between them, and the bounds.
            let first = (lowerBound / step).rounded(.up)
            let last = (upperBound / step).rounded(.down)
            let inner = first <= last ? (Int(first) ... Int(last)).map { Double($0) * step } : []
            return ([lowerBound] + inner.filter { $0 > lowerBound && $0 < upperBound } + [upperBound])
        }
        let count = Int(((upperBound - lowerBound) / step).rounded())
        return (0 ... Swift.max(count, 0)).map { lowerBound + Double($0) * step }
    }

    /// The round number nearest a rough step: ECharts' `nice`, rounding.
    static func roundStep(_ rough: Double) -> Double {
        guard rough > 0, rough.isFinite else { return 1 }
        let magnitude = pow(10, floor(log10(rough)))
        let fraction = rough / magnitude
        let round: Double
        if fraction < 1.5 {
            round = 1
        } else if fraction < 2.5 {
            round = 2
        } else if fraction < 4 {
            round = 3
        } else if fraction < 7 {
            round = 5
        } else {
            round = 10
        }
        return round * magnitude
    }
}
#endif
