import SwiftUI

/// Where an element of an ``HAPictureElements`` sits over its picture, as the frontend's element
/// `style` says it: its `left` and `top`, a share of the picture or points from its corner, the
/// point of the element put there (its centre, for the default `translate(-50%, -50%)`), and the
/// width it is given when its style names one.
public struct HAPictureElementPlacement: Equatable, Sendable {
    /// A CSS length: a share of the picture's width or height, or points.
    public enum Length: Equatable, Sendable {
        /// `50%` is `0.5`.
        case fraction(Double)
        case points(Double)

        func resolved(in length: CGFloat) -> CGFloat {
            switch self {
            case let .fraction(fraction): length * fraction
            case let .points(points): points
            }
        }
    }

    public var left: Length?
    public var top: Length?
    public var anchor: UnitPoint
    public var width: Length?

    public init(left: Length? = nil, top: Length? = nil, anchor: UnitPoint = .center, width: Length? = nil) {
        self.left = left
        self.top = top
        self.anchor = anchor
        self.width = width
    }
}

extension HAPictureElementPlacement: FrontendComponent {
    public static var frontendComponentName: String { "hui-picture-elements-card" }
    public static var frontendComponentVersion: String { "2026-12-21" }
}

private struct HAPictureElementPlacementKey: LayoutValueKey {
    static let defaultValue = HAPictureElementPlacement()
}

public extension View {
    /// Places the view over the picture of the ``HAPictureElements`` it is an element of.
    func haPictureElementPlacement(_ placement: HAPictureElementPlacement) -> some View {
        layoutValue(key: HAPictureElementPlacementKey.self, value: placement)
    }
}

/// Lays elements over the whole of what it is given, each at its ``HAPictureElementPlacement``:
/// `.element { position: absolute }` in the picture's box.
struct HAPictureElementsLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for subview in subviews {
            let placement = subview[HAPictureElementPlacementKey.self]
            let width = placement.width?.resolved(in: bounds.width)
            subview.place(
                at: CGPoint(
                    x: bounds.minX + (placement.left?.resolved(in: bounds.width) ?? .zero),
                    y: bounds.minY + (placement.top?.resolved(in: bounds.height) ?? .zero)
                ),
                anchor: placement.anchor,
                proposal: ProposedViewSize(width: width, height: nil)
            )
        }
    }
}
