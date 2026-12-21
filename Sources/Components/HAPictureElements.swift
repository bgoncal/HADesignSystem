#if !os(watchOS)
import SwiftUI

/// A picture with icons, labels, badges and buttons placed over it, each where its
/// ``HAPictureElementPlacement`` says. The SwiftUI counterpart of the frontend's
/// `hui-picture-elements-card`.
public struct HAPictureElements<Picture: View, Elements: View>: View {
    private let title: String?
    private let aspectRatio: CGFloat?
    private let picture: Picture
    private let elements: Elements

    /// - Parameters:
    ///   - aspectRatio: Width over height, which the picture fills; `nil` keeps the picture's own.
    ///   - elements: What is put over the picture, each placed with `haPictureElementPlacement`.
    public init(
        title: String? = nil,
        aspectRatio: CGFloat? = nil,
        @ViewBuilder picture: () -> Picture,
        @ViewBuilder elements: () -> Elements
    ) {
        self.title = title
        self.aspectRatio = aspectRatio
        self.picture = picture()
        self.elements = elements()
    }

    public var body: some View {
        HACard(header: title) {
            Group {
                if let aspectRatio {
                    // The picture fills a box of the card's width and the ratio's height, which the
                    // elements are placed in.
                    HAPictureElementsBox(aspectRatio: aspectRatio) {
                        picture
                    }
                } else {
                    picture
                        .frame(maxWidth: .infinity)
                }
            }
            .overlay {
                HAPictureElementsLayout {
                    elements
                }
            }
            .clipped()
        }
    }
}

#Preview {
    HAPictureElements(title: "Ground floor", aspectRatio: 16 / 9) {
        LinearGradient(colors: [.blue.opacity(0.3), .green.opacity(0.3)], startPoint: .top, endPoint: .bottom)
    } elements: {
        MaterialDesignIconsImage(icon: .lightbulbIcon, size: 24)
            .foregroundStyle(Color.haPrimary)
            .haPictureElementPlacement(.init(left: .fraction(0.25), top: .fraction(0.3)))
        Text(verbatim: "21.5 °C")
            .padding(DesignSystem.Spaces.one)
            .haPictureElementPlacement(.init(left: .fraction(0.7), top: .fraction(0.6)))
        Text(verbatim: "Top left")
            .haPictureElementPlacement(.init(left: .points(8), top: .points(8), anchor: .topLeading))
    }
    .padding()
}

extension HAPictureElements: FrontendComponent {
    public static var frontendComponentName: String { "hui-picture-elements-card" }
    public static var frontendComponentVersion: String { "2026-12-21" }
}

#endif
