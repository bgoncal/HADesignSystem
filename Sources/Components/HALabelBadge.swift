#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// A coloured ring — optionally filled with a picture — with a pill label straddling its lower edge
/// and a caption beneath. The SwiftUI counterpart of the frontend's `ha-label-badge`.
///
/// The label overlaps the ring rather than sitting under it, which is what makes the badge read as
/// one object; the description below belongs to the badge but is not part of it.
public struct HALabelBadge: View {
    private let label: String?
    private let description: String?
    private let image: Image?
    private let value: String?
    private let icon: MaterialDesignIcons?
    private let color: Color

    /// - Parameter image: Fills the ring. The package fetches nothing, so the caller hands in a
    ///   resolved `Image`, as ``HASelectBox`` and ``HAPictureCard`` do.
    public init(
        label: String? = nil,
        description: String? = nil,
        image: Image? = nil,
        value: String? = nil,
        icon: MaterialDesignIcons? = nil,
        color: Color = .haSuccessColor
    ) {
        self.label = label
        self.description = description
        self.image = image
        self.value = value
        self.icon = icon
        self.color = color
    }

    private static let size: CGFloat = 64

    public var body: some View {
        VStack(spacing: DesignSystem.Spaces.half) {
            ZStack(alignment: .bottom) {
                Circle()
                    .strokeBorder(color, lineWidth: 2)
                    .background(
                        Circle().fill(Color.haCardBackground)
                    )
                    .overlay {
                        if let image {
                            image
                                .resizable()
                                .scaledToFill()
                                .clipShape(Circle())
                                .padding(2)
                        } else if let value {
                            // `.value`: what the badge reads, shrunk to fit inside the ring.
                            Text(value)
                                .haFont(.system(size: 18, weight: .medium))
                                .lineLimit(1)
                                .minimumScaleFactor(0.4)
                                .padding(.horizontal, DesignSystem.Spaces.one)
                        } else if let icon {
                            MaterialDesignIconsImage(icon: icon, size: 28)
                        }
                    }
                    .frame(width: Self.size, height: Self.size)
                if let label {
                    Text(label.uppercased())
                        .haFont(.system(size: 10, weight: .medium))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .padding(.horizontal, DesignSystem.Spaces.one)
                        .padding(.vertical, DesignSystem.Spaces.micro)
                        .background(color)
                        .clipShape(Capsule())
                        // Straddles the ring's lower edge rather than clearing it.
                        .frame(maxWidth: Self.size + DesignSystem.Spaces.one)
                        .offset(y: DesignSystem.Spaces.one)
                }
            }
            // Room for the label hanging below the ring, so the caption is not pushed into it.
            .padding(.bottom, label == nil ? .zero : DesignSystem.Spaces.oneAndHalf)
            if let description {
                Text(description)
                    .haFont(.system(size: 12))
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .frame(maxWidth: Self.size + DesignSystem.Spaces.two)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HStack(alignment: .top, spacing: DesignSystem.Spaces.two) {
        HALabelBadge(label: "Label")
        HALabelBadge(label: "Label", description: "Description")
        HALabelBadge(description: "Description", color: .haPrimary)
        HALabelBadge(label: "Big label that truncates", description: "Description", color: .haWarningColor)
        HALabelBadge(label: "°C", description: "Kitchen", value: "21.5", color: .haPrimary)
        HALabelBadge(label: "Home", description: "Anne", icon: .accountIcon)
    }
    .padding()
}

extension HALabelBadge: FrontendComponent {
    public static var frontendComponentName: String { "ha-label-badge" }
    public static var frontendComponentVersion: String { "2026-08-28" }
}

#endif
