import SwiftUI

/// A pill, or a rectangle with the corners a theme gives what is a pill.
public struct HAPillShape: InsettableShape {
    private let radius: CGFloat?
    private let isCircle: Bool
    private var inset: CGFloat = 0

    /// - Parameters:
    ///   - radius: ``HARadii/pill(_:)``; `nil` is a pill.
    ///   - isCircle: what is a circle, and not a pill, without the theme's corners.
    public init(radius: CGFloat?, isCircle: Bool = false) {
        self.radius = radius
        self.isCircle = isCircle
    }

    public func path(in rect: CGRect) -> Path {
        let rect = rect.insetBy(dx: inset, dy: inset)
        guard let radius, radius < min(rect.width, rect.height) / 2 else {
            // A capsule's corners are continuous, which makes a square one not quite a circle.
            return isCircle ? Circle().path(in: rect) : Capsule().path(in: rect)
        }
        return RoundedRectangle(cornerRadius: max(radius - inset, 0)).path(in: rect)
    }

    public func inset(by amount: CGFloat) -> HAPillShape {
        var shape = self
        shape.inset += amount
        return shape
    }
}
