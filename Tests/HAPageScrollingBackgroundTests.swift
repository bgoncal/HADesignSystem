#if os(iOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing

/// A page's background that scrolls with the content instead of staying where it is.
@MainActor
@Suite("Background that scrolls with the page")
struct HAPageScrollingBackgroundTests {
    /// A phone's page, under a bar of 100 points and over one of 34.
    private static let page = CGRect(x: 0, y: -100, width: 402, height: 874)
    private static let safeSize = CGSize(width: 402, height: 740)

    @Test("A background stays where it is unless told otherwise")
    func fixedByDefault() {
        #expect(HAPageBackground(color: .red).isFixed)
        #expect(!HAPageBackground(color: .red, isFixed: false).isFixed)
    }

    @Test("It is laid out from the top edge of the page to the end of its content")
    func tallContent() {
        let size = HAPageScrollingBackground.layoutSize(
            page: Self.page,
            safeSize: Self.safeSize,
            contentHeight: 2000
        )
        #expect(size == CGSize(width: 402, height: 2134))
    }

    @Test("Content shorter than the page still has all of the page behind it")
    func shortContent() {
        let size = HAPageScrollingBackground.layoutSize(
            page: Self.page,
            safeSize: Self.safeSize,
            contentHeight: 50
        )
        #expect(size == Self.page.size)
    }

    @Test("The filtered picture of a tall page has fewer pixels")
    func filteredPictureScale() {
        let filter = HABackdropFilter.none
        #expect(HAPageBackgroundModifier.scale(of: Self.page.size, filter: filter) == 2)
        let tall = CGSize(width: 402, height: 16384)
        #expect(HAPageBackgroundModifier.scale(of: tall, filter: filter) == 0.5)
        let large = CGSize(width: 4000, height: 4000)
        #expect(HAPageBackgroundModifier.scale(of: large, filter: filter) == 1)
    }

    @Test("Only a background that is not fixed moves with the content", arguments: [true, false])
    func moves(isFixed: Bool) async throws {
        let screen = Screen(isFixed: isFixed)
        defer { screen.window.isHidden = true }
        // Red above, blue below, the change half way down the page or the content.
        try await screen.waitUntil { screen.color(atHeight: 0.1) == .top }
        let middle = screen.color(atHeight: 0.75)
        #expect(middle == (isFixed ? .bottom : .top))

        let scrollView = try #require(screen.scrollView)
        scrollView.setContentOffset(
            CGPoint(x: 0, y: scrollView.contentSize.height - scrollView.bounds.height),
            animated: false
        )
        if isFixed {
            try await Task.sleep(for: .milliseconds(300))
            #expect(screen.color(atHeight: 0.1) == .top)
        } else {
            try await screen.waitUntil { screen.color(atHeight: 0.1) == .bottom }
        }
        #expect(screen.color(atHeight: 0.9) == .bottom)
    }
}

/// A page four screens tall in a window, and the colours it shows.
@MainActor
private final class Screen {
    enum Half {
        case top, bottom, neither
    }

    private struct TimedOut: Error {}

    private struct Page: View {
        let isFixed: Bool

        var body: some View {
            ScrollView {
                Color.clear
                    .frame(height: 1600)
                    .frame(maxWidth: .infinity)
                    .haPageBackgroundContent()
            }
            .haPageBackground(HAPageBackground(
                color: .white,
                layers: [HAPageBackgroundLayer(content: .gradient(HAPageBackgroundGradient(
                    direction: .angle(180),
                    stops: [
                        .init(color: Color(red: 1, green: 0, blue: 0), location: 0),
                        .init(color: Color(red: 1, green: 0, blue: 0), location: 0.5),
                        .init(color: Color(red: 0, green: 0, blue: 1), location: 0.5),
                        .init(color: Color(red: 0, green: 0, blue: 1), location: 1),
                    ]
                )))],
                isFixed: isFixed
            ))
        }
    }

    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 400))

    init(isFixed: Bool) {
        window.rootViewController = UIHostingController(rootView: Page(isFixed: isFixed))
        window.isHidden = false
        window.layoutIfNeeded()
    }

    var scrollView: UIScrollView? {
        func find(in view: UIView) -> UIScrollView? {
            (view as? UIScrollView) ?? view.subviews.lazy.compactMap(find).first
        }
        return find(in: window)
    }

    /// The colour in the middle of the window, at this part of its height.
    func color(atHeight part: CGFloat) -> Half {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { context in
            // Without an app around the test, the window server has no picture of the window to give.
            window.layer.render(in: context.cgContext)
        }
        var pixel = [UInt8](repeating: 0, count: 4)
        guard let cgImage = image.cgImage, let context = CGContext(
            data: &pixel,
            width: 1,
            height: 1,
            bitsPerComponent: 8,
            bytesPerRow: 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return .neither }
        let size = window.bounds.size
        context.draw(cgImage, in: CGRect(
            x: -size.width / 2,
            y: -(size.height - (size.height * part).rounded()),
            width: size.width,
            height: size.height
        ))
        if pixel[0] > 200, pixel[2] < 80 { return .top }
        if pixel[2] > 200, pixel[0] < 80 { return .bottom }
        return .neither
    }

    func waitUntil(_ condition: () -> Bool) async throws {
        for _ in 0 ..< 50 {
            if condition() { return }
            try await Task.sleep(for: .milliseconds(100))
        }
        throw TimedOut()
    }
}
#endif
