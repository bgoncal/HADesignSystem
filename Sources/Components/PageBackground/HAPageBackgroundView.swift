#if !os(watchOS)
import SwiftUI

/// What is behind a page, from edge to edge: the SwiftUI counterpart of the frontend's
/// `hui-view-background`. It takes no part in the page: it is not read out and takes no touches.
///
/// It stays where it is while the page scrolls over it, the frontend's `fixed`. For one that scrolls
/// with the content there is `haPageBackground(_:)`, which knows where the content is.
public struct HAPageBackgroundView: View {
    private let background: HAPageBackground

    public init(_ background: HAPageBackground) {
        self.background = background
    }

    public var body: some View {
        background.color
            .overlay {
                if !background.layers.isEmpty {
                    Canvas(opaque: false, rendersAsynchronously: false) { context, size in
                        Self.draw(background.layers, in: context, size: size)
                    }
                    .opacity(background.opacity)
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    /// Draws them over an area of this size, the one in front last.
    static func draw(_ layers: [HAPageBackgroundLayer], in context: GraphicsContext, size: CGSize) {
        for layer in layers.reversed() {
            draw(layer, in: context, size: size)
        }
    }

    private static func draw(_ layer: HAPageBackgroundLayer, in context: GraphicsContext, size: CGSize) {
        switch layer.content {
        case let .gradient(gradient):
            gradient.draw(in: context, size: size)
        case let .image(image, natural):
            let frame = HAPageBackgroundLayer.frame(of: natural, in: size, size: layer.size, position: layer.position)
            guard frame.width > 0, frame.height > 0 else {
                return
            }
            if layer.repeats {
                context.fill(
                    Path(CGRect(origin: .zero, size: size)),
                    with: .tiledImage(image, origin: frame.origin, scale: frame.width / natural.width)
                )
            } else {
                context.draw(image, in: frame)
            }
        }
    }
}

#Preview {
    HAPageBackgroundView(HAPageBackground(
        color: .haCardBackground,
        layers: [
            HAPageBackgroundLayer(content: .gradient(HAPageBackgroundGradient(
                direction: .angle(135),
                stops: [.init(color: .haPrimary, location: 0), .init(color: .haWarningColor, location: 1)]
            ))),
        ]
    ))
    .ignoresSafeArea()
}

extension HAPageBackgroundView: FrontendComponent {
    public static var frontendComponentName: String { "hui-view-background" }
    public static var frontendComponentVersion: String { "2026-12-15" }
}
#endif
