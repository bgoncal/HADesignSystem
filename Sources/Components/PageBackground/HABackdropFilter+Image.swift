#if !os(watchOS)
import CoreImage
import UIKit

extension HABackdropFilter {
    /// The colours are worked on as they are stored, which is how the browser does it.
    private static let renderer = CIContext(options: [.workingColorSpace: NSNull(), .cacheIntermediates: false])

    /// A picture with the filter over it, of the same size. `nil` when it cannot be drawn.
    ///
    /// - Parameter scale: the picture's pixels to a point.
    func apply(to picture: CGImage, scale: CGFloat) -> CGImage? {
        let source = CIImage(cgImage: picture)
        let filtered = steps.reduce(source) { image, step in
            switch step {
            case let .blur(radius):
                // Beyond the edges there is more of the edge, not nothing: it would darken them.
                image.clampedToExtent()
                    .applyingGaussianBlur(sigma: radius * scale)
                    .cropped(to: source.extent)
            case let .brightness(amount):
                image.applying(Self.scaled(amount))
            case let .contrast(amount):
                image.applying(Self.scaled(amount, plus: (1 - amount) / 2))
            case let .saturate(amount):
                image.applying(Self.saturated(amount))
            }
        }
        return Self.renderer.createCGImage(
            filtered,
            from: source.extent,
            format: .RGBA8,
            colorSpace: picture.colorSpace ?? CGColorSpace(name: CGColorSpace.sRGB)
        )
    }

    /// What each of red, green and blue becomes: as much of the three as its row says, and a bit more.
    struct ColorMatrix: Equatable {
        var red: [Double]
        var green: [Double]
        var blue: [Double]
        var bias = 0.0
    }

    static func scaled(_ amount: Double, plus bias: Double = 0) -> ColorMatrix {
        ColorMatrix(red: [amount, 0, 0], green: [0, amount, 0], blue: [0, 0, amount], bias: bias)
    }

    /// The matrix the Filter Effects specification gives for `saturate()`.
    static func saturated(_ amount: Double) -> ColorMatrix {
        let luminance = [0.213, 0.715, 0.072]
        func row(_ own: Int) -> [Double] {
            luminance.enumerated().map { index, weight in
                weight * (1 - amount) + (index == own ? amount : 0)
            }
        }
        return ColorMatrix(red: row(0), green: row(1), blue: row(2))
    }
}

private extension CIImage {
    func applying(_ matrix: HABackdropFilter.ColorMatrix) -> CIImage {
        func vector(_ row: [Double]) -> CIVector {
            CIVector(x: row[0], y: row[1], z: row[2], w: 0)
        }
        return applyingFilter("CIColorMatrix", parameters: [
            "inputRVector": vector(matrix.red),
            "inputGVector": vector(matrix.green),
            "inputBVector": vector(matrix.blue),
            "inputBiasVector": CIVector(x: matrix.bias, y: matrix.bias, z: matrix.bias, w: 0),
        ])
        // The browser keeps each step's colours within what can be shown.
        .applyingFilter("CIColorClamp")
    }
}
#endif
