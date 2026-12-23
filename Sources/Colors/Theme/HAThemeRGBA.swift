import Foundation

/// A colour of a theme in sRGB: each channel 0–255, the opacity 0–1.
public struct HAThemeRGBA: Equatable, Hashable, Sendable {
    public let red: Double
    public let green: Double
    public let blue: Double
    public let alpha: Double

    public init(red: Double, green: Double, blue: Double, alpha: Double = 1) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }

    /// This colour as it is seen over another.
    func over(_ below: HAThemeRGBA) -> HAThemeRGBA {
        let total = alpha + below.alpha * (1 - alpha)
        guard total > 0 else {
            return below
        }
        func channel(_ above: Double, _ under: Double) -> Double {
            (above * alpha + under * below.alpha * (1 - alpha)) / total
        }
        return HAThemeRGBA(
            red: channel(red, below.red),
            green: channel(green, below.green),
            blue: channel(blue, below.blue),
            alpha: total
        )
    }

    #if !os(watchOS)
    /// How light it is, from 0 for black to 1 for white (WCAG's relative luminance).
    var luminance: Double {
        ColorContrast.relativeLuminance(red: red / 255, green: green / 255, blue: blue / 255)
    }
    #endif
}
