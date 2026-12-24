#if !os(watchOS)
import SwiftUI

/// The pictures and gradients behind a page's content, moving with it. It goes in the content's
/// background.
///
/// It is laid out over the whole content, which can be many screens tall, but only the part on
/// screen is ever drawn: a picture of all of it would not fit in memory.
struct HAPageScrollingBackgroundView: View {
    let scrolling: HAPageScrollingBackground

    var body: some View {
        GeometryReader { proxy in
            let content = proxy.frame(in: .named(HAPageBackdrop.space))
            let page = scrolling.page
            ZStack(alignment: .topLeading) {
                if !scrolling.background.layers.isEmpty {
                    Canvas(opaque: false, rendersAsynchronously: false) { context, _ in
                        var context = context
                        context.translateBy(x: 0, y: content.minY)
                        // A picture that covers the content can be larger than it.
                        context.clip(to: Path(CGRect(origin: .zero, size: scrolling.layoutSize)))
                        HAPageBackgroundView.draw(
                            scrolling.background.layers,
                            in: context,
                            size: scrolling.layoutSize
                        )
                    }
                    .frame(width: page.width, height: page.height)
                    .opacity(scrolling.background.opacity)
                }
            }
            .animation(.easeOut(duration: 0.2), value: scrolling.background.layers.count)
            // Back over the screen, from wherever the content has been scrolled to.
            .offset(x: page.minX - content.minX, y: page.minY - content.minY)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

#Preview {
    ScrollView {
        VStack {
            ForEach(0 ..< 30) { row in
                HACard {
                    Text("Row \(row)")
                        .padding()
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .padding()
        .haPageBackgroundContent()
    }
    .haPageBackground(HAPageBackground(
        color: .haCardBackground,
        layers: [HAPageBackgroundLayer(content: .gradient(HAPageBackgroundGradient(
            direction: .angle(180),
            stops: [.init(color: .haPrimary, location: 0), .init(color: .haWarningColor, location: 1)]
        )))],
        isFixed: false
    ))
}
#endif
