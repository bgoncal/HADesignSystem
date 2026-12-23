import SwiftUI

/// The dot a picker shows a color by: the circle the frontend's `ha-color-picker` draws in front
/// of a color's name, outlined so that one close to the surface still shows.
public struct HAColorSwatch: View {
    private let color: Color?

    private static let size: CGFloat = 20

    /// - Parameter color: `nil` for a value that names no color, which the dot is grey for.
    public init(_ color: Color?) {
        self.color = color
    }

    public var body: some View {
        Circle()
            .fill(color ?? Color.gray.opacity(0.3))
            .overlay(Circle().strokeBorder(Color.gray.opacity(0.4), lineWidth: 1))
            .frame(width: Self.size, height: Self.size)
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
    }
}

#Preview {
    HStack {
        HAColorSwatch(.red)
        HAColorSwatch(.white)
        HAColorSwatch(nil)
    }
}
