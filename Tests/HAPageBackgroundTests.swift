#if !os(watchOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing

/// Where the picture or the gradient behind a page goes, as CSS places it.
struct HAPageBackgroundTests {
    private static let page = CGSize(width: 400, height: 800)
    private static let picture = CGSize(width: 200, height: 100)

    @Test func aCoveringPictureIsCutAtItsSides() {
        let frame = HAPageBackgroundLayer.frame(of: Self.picture, in: Self.page, size: .cover, position: .center)
        #expect(frame == CGRect(x: -600, y: 0, width: 1600, height: 800))
    }

    @Test func aContainedPictureIsPutWhereThePositionSays() {
        let bottom = HAPageBackgroundLayer.frame(of: Self.picture, in: Self.page, size: .contain, position: .bottom)
        #expect(bottom == CGRect(x: 0, y: 600, width: 400, height: 200))
    }

    @Test func aPictureCanKeepItsSizeOrTakeThePages() {
        let own = HAPageBackgroundLayer.frame(of: Self.picture, in: Self.page, size: .auto, position: .topTrailing)
        #expect(own == CGRect(x: 200, y: 0, width: 200, height: 100))
        let pages = HAPageBackgroundLayer.frame(of: Self.picture, in: Self.page, size: .stretch, position: .center)
        #expect(pages == CGRect(origin: .zero, size: Self.page))
    }

    @Test func aPictureWithoutASizeIsNotDrawn() {
        #expect(HAPageBackgroundLayer.frame(of: .zero, in: Self.page, size: .cover, position: .center) == .zero)
    }

    @Test(arguments: [
        (0.0, CGPoint(x: 200, y: 800), CGPoint(x: 200, y: 0)),
        (90.0, CGPoint(x: 0, y: 400), CGPoint(x: 400, y: 400)),
        (180.0, CGPoint(x: 200, y: 0), CGPoint(x: 200, y: 800)),
    ])
    func aGradientRunsAlongItsAngle(degrees: Double, start: CGPoint, end: CGPoint) {
        let line = HAPageBackgroundGradient.line(degrees: degrees, in: Self.page)
        #expect(abs(line.start.x - start.x) < 0.001 && abs(line.start.y - start.y) < 0.001)
        #expect(abs(line.end.x - end.x) < 0.001 && abs(line.end.y - end.y) < 0.001)
    }

    /// In a square a corner is at 45 degrees; in a page twice as tall as wide the line leans over,
    /// so that the two corners beside it are both halfway.
    @Test func aGradientTowardsACornerFollowsThePagesProportions() {
        let square = CGSize(width: 100, height: 100)
        #expect(abs(HAPageBackgroundGradient.degrees(towards: .topTrailing, in: square) - 45) < 0.001)
        #expect(abs(HAPageBackgroundGradient.degrees(towards: .bottomLeading, in: square) + 135) < 0.001)
        let tall = HAPageBackgroundGradient.degrees(towards: .topTrailing, in: Self.page)
        #expect(abs(tall - 63.435) < 0.001)
    }
}
#endif
