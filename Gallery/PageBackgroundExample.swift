#if !os(watchOS)
import HADesignSystemKit
import HAIconicKit
import SwiftUI

/// A see-through card on a page with a background. Gallery scaffolding, not a component.
struct PageBackgroundExample: View {
    let background: HAPageBackground

    var body: some View {
        HATileCard(icon: .lightbulbIcon, primary: "Ceiling", secondary: "On")
            .padding(DesignSystem.Spaces.three)
            .frame(maxWidth: .infinity, minHeight: 140, alignment: .top)
            .background(HAPageBackgroundView(background))
            .environment(\.haThemePalette, .galleryGlass)
    }

    /// A picture wider than it is tall, with a corner that tells which way up it is.
    static let picture: UIImage = UIGraphicsImageRenderer(size: CGSize(width: 60, height: 40)).image { context in
        UIColor.systemTeal.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 60, height: 40))
        UIColor.systemIndigo.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 20, height: 20))
        UIColor.systemOrange.setFill()
        context.cgContext.fillEllipse(in: CGRect(x: 32, y: 12, width: 20, height: 20))
    }

    static func image(
        size: HAPageBackgroundLayer.Size,
        position: UnitPoint = .center,
        repeats: Bool = false,
        opacity: Double = 1
    ) -> HAPageBackground {
        HAPageBackground(
            color: .haNeutralQuietFill,
            layers: [HAPageBackgroundLayer(
                content: .image(Image(uiImage: picture), size: picture.size),
                size: size,
                position: position,
                repeats: repeats
            )],
            opacity: opacity
        )
    }

    static func gradient(_ direction: HAPageBackgroundGradient.Direction) -> HAPageBackground {
        HAPageBackground(
            color: .haNeutralQuietFill,
            layers: [HAPageBackgroundLayer(content: .gradient(HAPageBackgroundGradient(
                direction: direction,
                stops: [
                    .init(color: Color(red: 0.1, green: 0.2, blue: 0.6), location: 0),
                    .init(color: Color(red: 0.8, green: 0.3, blue: 0.5), location: 0.6),
                    .init(color: Color(red: 1, green: 0.8, blue: 0.4), location: 1),
                ]
            )))]
        )
    }
}

#Preview {
    PageBackgroundExample(background: PageBackgroundExample.gradient(.angle(135)))
}
#endif
