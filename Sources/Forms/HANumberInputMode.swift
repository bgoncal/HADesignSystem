import Foundation

/// How an ``HANumberInput`` takes its number, as the frontend's number selector's `mode`.
public enum HANumberInputMode: String, CaseIterable, Sendable {
    /// A box to type the number in.
    case box
    /// A slider between the lowest and the highest value, with a box beside it.
    case slider
}
