#if !os(watchOS)
import SwiftUI

/// A map on a card, with its title over it: the SwiftUI counterpart of the frontend's
/// `hui-map-card` outside the map dashboard. The map is ``HAMap``: the places, a marker each, the
/// zones with their radius, and the Reset focus button over it.
///
/// Given a number of rows by a grid it fills them; left to itself it is as tall as its
/// proportions make it for the width it gets, square unless the card's `aspect_ratio` says.
@available(iOS 17.0, *)
public struct HAMapCard: View {
    @Environment(\.haCardFillsHeight) private var fillsHeight
    private let title: String?
    private let places: [HAMapPlace]
    private let heightOverWidth: CGFloat
    private let labels: HAMap.Labels
    private let onSelect: (HAMapPlace) -> Void

    /// - Parameters:
    ///   - heightOverWidth: how tall the map is for its width where no grid decides: the
    ///     frontend's `aspect_ratio`, square when the card names none.
    ///   - onSelect: a tap on a marker, which the frontend answers with the entity's details.
    public init(
        title: String? = nil,
        places: [HAMapPlace],
        heightOverWidth: CGFloat = 1,
        labels: HAMap.Labels = HAMap.Labels(),
        onSelect: @escaping (HAMapPlace) -> Void = { _ in }
    ) {
        self.title = title
        self.places = places
        self.heightOverWidth = heightOverWidth
        self.labels = labels
        self.onSelect = onSelect
    }

    public var body: some View {
        HACard(header: title) {
            if fillsHeight {
                map
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Color.clear
                    .aspectRatio(1 / max(heightOverWidth, 0.01), contentMode: .fit)
                    .overlay { map }
            }
        }
    }

    private var map: some View {
        HAMap(places: places, showsControls: true, labels: labels, onSelect: onSelect)
    }
}

@available(iOS 17.0, *)
#Preview {
    HAMapCard(
        title: "Home",
        places: [
            HAMapPlace(
                id: "zone.home",
                name: "Home",
                label: "Home",
                latitude: 52.3731,
                longitude: 4.8922,
                radius: 120,
                isZone: true,
                color: .orange
            ),
            HAMapPlace(id: "person.anne", name: "Anne", label: "A", latitude: 52.37, longitude: 4.895),
        ],
        heightOverWidth: 9 / 16
    )
    .padding()
    .background(Color.haNeutralQuietFill)
}

@available(iOS 17.0, *)
extension HAMapCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-map-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
