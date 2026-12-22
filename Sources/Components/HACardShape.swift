#if !os(watchOS)
import SwiftUI

/// A card's outline: a rounded rectangle whose radius never exceeds half its shorter side, the way
/// the browser caps a `border-radius`.
///
/// A theme can ask for a radius larger than a small card is tall (LCARS asks for 34 on a tile of
/// 56), and SwiftUI's own rounded rectangle, inset for a border, then leaves marks where the
/// straight sides should have gone.
struct HACardShape: InsettableShape {
    var cornerRadius: CGFloat
    var inset: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        Self.path(in: rect.insetBy(dx: inset, dy: inset), cornerRadius: cornerRadius - inset)
    }

    func inset(by amount: CGFloat) -> HACardShape {
        HACardShape(cornerRadius: cornerRadius, inset: inset + amount)
    }

    /// The outline for a rectangle, empty when there is nothing left of it.
    static func path(in rect: CGRect, cornerRadius: CGFloat) -> Path {
        guard rect.width > 0, rect.height > 0 else {
            return Path()
        }
        let limit = min(rect.width, rect.height) / 2
        guard cornerRadius >= limit else {
            return Path(roundedRect: rect, cornerRadius: max(cornerRadius, 0))
        }
        // Rounded all the way: two half circles joined by the longer sides. Drawn arc by arc,
        // because the system's rounded rectangle at exactly this radius strokes stray marks where
        // the shorter sides have no straight part left.
        let radius = limit
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + radius, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - radius, y: rect.minY))
        path.addArc(
            center: CGPoint(x: rect.maxX - radius, y: rect.minY + radius),
            radius: radius,
            startAngle: .degrees(-90),
            endAngle: .degrees(0),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - radius))
        path.addArc(
            center: CGPoint(x: rect.maxX - radius, y: rect.maxY - radius),
            radius: radius,
            startAngle: .degrees(0),
            endAngle: .degrees(90),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: rect.minX + radius, y: rect.maxY))
        path.addArc(
            center: CGPoint(x: rect.minX + radius, y: rect.maxY - radius),
            radius: radius,
            startAngle: .degrees(90),
            endAngle: .degrees(180),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + radius))
        path.addArc(
            center: CGPoint(x: rect.minX + radius, y: rect.minY + radius),
            radius: radius,
            startAngle: .degrees(180),
            endAngle: .degrees(270),
            clockwise: false
        )
        path.closeSubpath()
        return path
    }
}

#Preview {
    HStack(spacing: DesignSystem.Spaces.two) {
        HACardShape(cornerRadius: 12).strokeBorder(Color.haPrimary, lineWidth: 2).frame(width: 120, height: 56)
        HACardShape(cornerRadius: 34).strokeBorder(Color.haPrimary, lineWidth: 2).frame(width: 120, height: 56)
    }
    .padding()
}
#endif
