#if !os(watchOS)
import SwiftUI

/// A CSS gradient behind a page.
public struct HAPageBackgroundGradient: Equatable {
    public enum Direction: Equatable, Sendable {
        /// Degrees clockwise from upwards, CSS's way of counting.
        case angle(Double)
        /// Towards a corner of the page (`to top right`): the colour halfway runs through the two
        /// corners beside it, whatever the page's proportions.
        case corner(UnitPoint)
        /// Outwards from a point, as far as the page's furthest corner.
        case circle(center: UnitPoint)
        /// Outwards from a point, stretched to the page's proportions.
        case ellipse(center: UnitPoint)
    }

    public var direction: Direction
    public var stops: [Gradient.Stop]

    public init(direction: Direction, stops: [Gradient.Stop]) {
        self.direction = direction
        self.stops = stops
    }

    /// Where a gradient along a line starts and ends in a page, as CSS lays that line: through the
    /// middle, and just long enough for the first and last colours to be in two of its corners.
    static func line(degrees: Double, in size: CGSize) -> (start: CGPoint, end: CGPoint) {
        let angle = degrees * .pi / 180
        let across = CGFloat(sin(angle))
        let up = CGFloat(cos(angle))
        let half = (abs(size.width * across) + abs(size.height * up)) / 2
        let middle = CGPoint(x: size.width / 2, y: size.height / 2)
        return (
            CGPoint(x: middle.x - across * half, y: middle.y + up * half),
            CGPoint(x: middle.x + across * half, y: middle.y - up * half)
        )
    }

    /// The angle of a gradient towards a corner, at right angles to the diagonal between the two
    /// others.
    static func degrees(towards corner: UnitPoint, in size: CGSize) -> Double {
        let across = (corner.x < 0.5 ? -1 : 1) * Double(size.height)
        let up = (corner.y < 0.5 ? 1 : -1) * Double(size.width)
        return atan2(across, up) * 180 / .pi
    }

    /// Draws it over the whole of a page.
    func draw(in context: GraphicsContext, size: CGSize) {
        let page = CGRect(origin: .zero, size: size)
        let gradient = Gradient(stops: stops)
        switch direction {
        case let .angle(degrees):
            let line = Self.line(degrees: degrees, in: size)
            context.fill(Path(page), with: .linearGradient(gradient, startPoint: line.start, endPoint: line.end))
        case let .corner(corner):
            let line = Self.line(degrees: Self.degrees(towards: corner, in: size), in: size)
            context.fill(Path(page), with: .linearGradient(gradient, startPoint: line.start, endPoint: line.end))
        case let .circle(center):
            let point = CGPoint(x: size.width * center.x, y: size.height * center.y)
            let radius = hypot(max(point.x, size.width - point.x), max(point.y, size.height - point.y))
            context.fill(
                Path(page),
                with: .radialGradient(gradient, center: point, startRadius: 0, endRadius: radius)
            )
        case let .ellipse(center):
            let point = CGPoint(x: size.width * center.x, y: size.height * center.y)
            let horizontal = max(point.x, size.width - point.x) * 2.squareRoot()
            let vertical = max(point.y, size.height - point.y) * 2.squareRoot()
            guard horizontal > 0, vertical > 0 else {
                return
            }
            // A circle, in a space squeezed to the ellipse's proportions.
            let squeeze = vertical / horizontal
            var squeezed = context
            squeezed.translateBy(x: point.x, y: point.y)
            squeezed.scaleBy(x: 1, y: squeeze)
            squeezed.fill(
                Path(CGRect(x: -point.x, y: -point.y / squeeze, width: size.width, height: size.height / squeeze)),
                with: .radialGradient(gradient, center: .zero, startRadius: 0, endRadius: horizontal)
            )
        }
    }
}
#endif
