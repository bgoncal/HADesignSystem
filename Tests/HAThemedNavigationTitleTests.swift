#if os(iOS)
@testable import HADesignSystemKit
import Testing
import UIKit

/// The colour a page gives its title in the system's navigation bar.
@MainActor
struct HAThemedNavigationTitleTests {
    private func page(color: UIColor?) -> (UIViewController, HAThemedNavigationTitleController, UINavigationController) {
        let page = UIViewController()
        let navigation = UINavigationController(rootViewController: page)
        // SwiftUI puts what a page is made of some levels under the controller the stack holds.
        let middle = UIViewController()
        page.addChild(middle)
        middle.didMove(toParent: page)
        let title = HAThemedNavigationTitleController(color: color)
        middle.addChild(title)
        title.didMove(toParent: middle)
        return (page, title, navigation)
    }

    @Test func theTitleOfThePageTakesTheColour() {
        let (page, _, navigation) = page(color: .orange)
        for appearance in [page.navigationItem.standardAppearance, page.navigationItem.scrollEdgeAppearance] {
            #expect(appearance?.titleTextAttributes[.foregroundColor] as? UIColor == .orange)
            #expect(appearance?.largeTitleTextAttributes[.foregroundColor] as? UIColor == .orange)
        }
        #expect(navigation.navigationBar.standardAppearance.titleTextAttributes[.foregroundColor] as? UIColor != .orange)
    }

    @Test func aPageWithoutAColourKeepsTheBarsOwnAppearance() {
        let (page, _, navigation) = page(color: nil)
        #expect(page.navigationItem.standardAppearance == nil)
        #expect(page.navigationItem.scrollEdgeAppearance == nil)
        _ = navigation
    }

    @Test func takingTheColourAwayGivesTheBarsAppearanceBack() {
        let (page, title, navigation) = page(color: .orange)
        title.color = .purple
        #expect(page.navigationItem.standardAppearance?.titleTextAttributes[.foregroundColor] as? UIColor == .purple)
        title.color = nil
        #expect(page.navigationItem.standardAppearance == nil)
        #expect(page.navigationItem.scrollEdgeAppearance == nil)
        _ = navigation
    }
}
#endif
