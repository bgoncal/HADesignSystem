#if !os(watchOS)
import SwiftUI

extension HAPageBackground {
    /// The strip the phone's clock and the navigation bar are over, in points.
    private static let topHeight: CGFloat = 100

    /// The scheme in which the clock and the bar over the top of the page can be read, going by how
    /// light the page is there: `nil` when it is the app's own.
    @MainActor
    func barColorScheme(size: CGSize, palette: HAThemePalette?, colorScheme: ColorScheme) -> ColorScheme? {
        guard palette != nil || !layers.isEmpty, size.width > 0, size.height > 0,
              let luminance = topLuminance(size: size, palette: palette, colorScheme: colorScheme) else {
            return nil
        }
        let scheme = ColorContrast.barColorScheme(overLuminance: luminance)
        return scheme == colorScheme ? nil : scheme
    }

    /// How light the top of the page is on average, 0 to 1.
    @MainActor
    private func topLuminance(size: CGSize, palette: HAThemePalette?, colorScheme: ColorScheme) -> Double? {
        let renderer = ImageRenderer(
            content: HAPageBackgroundView(self)
                .frame(width: size.width, height: size.height)
                .frame(height: min(Self.topHeight, size.height), alignment: .top)
                .clipped()
                .environment(\.haThemePalette, palette)
                .environment(\.colorScheme, colorScheme)
        )
        renderer.isOpaque = true
        renderer.scale = 0.2
        var pixel = [UInt8](repeating: 0, count: 4)
        guard let image = renderer.cgImage,
              let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(
                  data: &pixel,
                  width: 1,
                  height: 1,
                  bitsPerComponent: 8,
                  bytesPerRow: 4,
                  space: space,
                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
              ) else {
            return nil
        }
        context.interpolationQuality = .medium
        context.draw(image, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        return HAThemeRGBA(red: Double(pixel[0]), green: Double(pixel[1]), blue: Double(pixel[2])).luminance
    }
}

extension ColorContrast {
    /// Dark, for white text, where white is the easier of the two to read on a colour that light.
    static func barColorScheme(overLuminance luminance: Double) -> ColorScheme {
        ratio(1, luminance) > ratio(luminance, 0) ? .dark : .light
    }
}
#endif
