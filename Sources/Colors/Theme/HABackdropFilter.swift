import Foundation

/// What a theme does to what is behind a surface (`backdrop-filter`): a blur, and whatever it does
/// to the colours, in the order the theme lists them.
public struct HABackdropFilter: Equatable, Hashable, Sendable {
    /// One function of the filter. The amounts are CSS's: 1 leaves the picture as it is.
    public enum Step: Equatable, Hashable, Sendable {
        /// The standard deviation of the blur, in points.
        case blur(Double)
        case brightness(Double)
        case contrast(Double)
        case saturate(Double)

        /// Whether it leaves the picture as it is.
        var isIdentity: Bool {
            switch self {
            case let .blur(radius): radius <= 0
            case let .brightness(amount), let .contrast(amount), let .saturate(amount): amount == 1
            }
        }
    }

    public let steps: [Step]

    /// Leaves out the steps that change nothing, such as `contrast(1)`.
    public init(_ steps: [Step]) {
        self.steps = steps.filter { !$0.isIdentity }
    }

    /// The theme saying `none`, or nothing that shows.
    public static let none = HABackdropFilter([])

    public var isNone: Bool {
        steps.isEmpty
    }

    /// How far the picture is blurred in all: blurs one after another add up by their squares.
    public var blurRadius: Double {
        steps.reduce(0) { total, step in
            guard case let .blur(radius) = step else {
                return total
            }
            return (total * total + radius * radius).squareRoot()
        }
    }
}
