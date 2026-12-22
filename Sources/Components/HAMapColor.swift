#if !os(watchOS)
import SwiftUI
import UIKit

/// A colour as ``HAMap`` draws it: what a place's colour comes to in the map's colour scheme and
/// theme. Unlike a `Color`, which made twice from one theme variable is not equal to itself, two
/// of these are equal when they are the same colour, which is what lets the map tell a place that
/// changed from one that was only described again.
struct HAMapColor: Hashable {
    let red: Double
    let green: Double
    let blue: Double
    let alpha: Double

    init(red: Double, green: Double, blue: Double, alpha: Double = 1) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }

    /// - Parameter traits: where it is drawn: its colour scheme, and its theme where it has one.
    init(_ color: Color, in traits: UITraitCollection) {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        UIColor(color).resolvedColor(with: traits).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        self.init(red: Double(red), green: Double(green), blue: Double(blue), alpha: Double(alpha))
    }

    var uiColor: UIColor {
        UIColor(red: red, green: green, blue: blue, alpha: alpha)
    }
}
#endif
