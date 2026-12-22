#if !os(watchOS)
import SwiftUI

/// A theme's `box-shadow` for a card, drawn as the browser draws it: each shadow is the card's
/// rounded rectangle grown by its spread, moved by its offset and blurred, in the shadow's colour.
///
/// The shadows around a card stop at its edge, so they do not show through a card whose
/// background is see-through. The ones inside it (`inset`) are the reverse: everything but that
/// rectangle, cut off at the card's edge.
///
/// Drawn in one canvas rather than as blurred shapes, so that a dashboard of cards does not ask
/// for several blurs a card on every frame it scrolls.
struct HACardShadows: View {
    enum Placement {
        /// Under the card and around it. The view reaches past the card on every side.
        case around
        /// Over the card's background and under its content.
        case inside
    }

    let shadows: [HAThemeShadow]
    let cornerRadius: CGFloat
    let placement: Placement

    /// How far past the card the shadows around it can show: the offset, the spread and the
    /// whole of the blur (a blur of `b` fades out over `b` points either side of the edge).
    private var reach: CGFloat {
        guard placement == .around else {
            return 0
        }
        return shadows
            .map { CGFloat(max(abs($0.x), abs($0.y)) + max($0.spread, 0) + $0.blur) }
            .max()
            .map { ($0 + 1).rounded(.up) } ?? 0
    }

    var body: some View {
        let reach = reach
        Canvas { context, size in
            let card = CGRect(origin: .zero, size: size).insetBy(dx: reach, dy: reach)
            let cardPath = Self.rounded(card, radius: cornerRadius)
            var clipped = context
            switch placement {
            case .around:
                var outside = Path(CGRect(origin: .zero, size: size))
                outside.addPath(cardPath)
                clipped.clip(to: outside, style: FillStyle(eoFill: true))
            case .inside:
                clipped.clip(to: cardPath)
            }
            for shadow in shadows {
                clipped.drawLayer { layer in
                    layer.addFilter(.blur(radius: shadow.blur / 2))
                    layer.fill(
                        Self.path(of: shadow, card: card, cornerRadius: cornerRadius, placement: placement),
                        with: .color(Color(shadow.color)),
                        style: FillStyle(eoFill: true)
                    )
                }
            }
        }
        .padding(-reach)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// What a shadow fills before it is blurred: the card's rectangle grown by the spread and
    /// moved by the offset, or, inside the card, everything but that rectangle shrunk by it.
    static func path(of shadow: HAThemeShadow, card: CGRect, cornerRadius: CGFloat, placement: Placement) -> Path {
        let grow = placement == .around ? CGFloat(shadow.spread) : -CGFloat(shadow.spread)
        let box = card.insetBy(dx: -grow, dy: -grow).offsetBy(dx: CGFloat(shadow.x), dy: CGFloat(shadow.y))
        // A spread that shrinks the rectangle away leaves no shadow around it, and fills the inside.
        let shape = rounded(box, radius: cornerRadius + grow)
        guard placement == .inside else {
            return shape
        }
        // Far enough out that the blur never sees its outer edge.
        let far = CGFloat(abs(shadow.x) + abs(shadow.y) + abs(shadow.spread) + shadow.blur * 2) + 16
        var path = Path(card.insetBy(dx: -far, dy: -far))
        path.addPath(shape)
        return path
    }

    private static func rounded(_ rect: CGRect, radius: CGFloat) -> Path {
        HACardShape.path(in: rect, cornerRadius: radius)
    }
}

#Preview {
    let glass = [
        HAThemeShadow(x: 0, y: 6, blur: 16, color: HAThemeRGBA(red: 0, green: 0, blue: 0, alpha: 0.25)),
        HAThemeShadow(x: 0, y: 1, color: HAThemeRGBA(red: 255, green: 255, blue: 255, alpha: 0.8), isInset: true),
    ]
    return RoundedRectangle(cornerRadius: 18)
        .fill(Color.haCardBackground.opacity(0.5))
        .overlay { HACardShadows(shadows: glass.filter(\.isInset), cornerRadius: 18, placement: .inside) }
        .background { HACardShadows(shadows: glass.filter { !$0.isInset }, cornerRadius: 18, placement: .around) }
        .frame(width: 220, height: 96)
        .padding(40)
        .background(Color.haNeutralQuietFill)
}
#endif
