#if !os(watchOS)
import Foundation

/// How many items of a wrapping legend fit in its first rows, leaving room for the "More" item
/// after them when not all of them do: the frontend's `fitInRows`, which its
/// `LegendFitController` folds a chart's legend with.
public enum HALegendFit {
    /// The rows a legend folds to.
    public static let maximumRows = 2
    /// The rows a narrow legend folds to, as on a phone, which fits about one item a row.
    public static let narrowMaximumRows = 3
    /// The widest a legend is narrow at.
    public static let narrowWidth: CGFloat = 450

    /// - Parameters:
    ///   - widths: each item's width, in order.
    ///   - moreWidth: the width of the "More" item.
    ///   - rowWidth: the width the legend has.
    ///   - gap: between two items of a row.
    /// - Returns: how many items to show folded; all of them when they fit.
    public static func fit(
        widths: [CGFloat],
        moreWidth: CGFloat,
        rowWidth: CGFloat,
        gap: CGFloat,
        maxRows: Int
    ) -> Int {
        func fits(_ end: CGFloat, _ width: CGFloat) -> Bool {
            end == 0 || end + gap + width <= rowWidth
        }
        var rows = 1
        var end: CGFloat = 0
        var fit = 0
        for (index, width) in widths.enumerated() {
            if rows < maxRows || fits(end, moreWidth) {
                fit = index
            }
            if fits(end, width) {
                end += (end == 0 ? 0 : gap) + width
            } else {
                rows += 1
                end = width
            }
            if rows > maxRows {
                return fit
            }
        }
        return widths.count
    }

    /// The rows a legend of a width folds to.
    public static func maxRows(forWidth width: CGFloat) -> Int {
        width <= narrowWidth ? narrowMaximumRows : maximumRows
    }
}
#endif
