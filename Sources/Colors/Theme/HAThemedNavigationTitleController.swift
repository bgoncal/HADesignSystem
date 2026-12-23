#if !os(watchOS)
import UIKit

/// The invisible part of a page that colours the page's title. See ``HAThemedNavigationTitle``.
final class HAThemedNavigationTitleController: UIViewController {
    var color: UIColor? {
        didSet {
            if color != oldValue {
                apply()
            }
        }
    }

    private var isApplied = false

    init(color: UIColor?) {
        self.color = color
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    override func loadView() {
        view = UIView()
        view.isUserInteractionEnabled = false
        view.isAccessibilityElement = false
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        apply()
    }

    override func didMove(toParent parent: UIViewController?) {
        super.didMove(toParent: parent)
        apply()
    }

    /// The controller the navigation stack holds for the page this view is somewhere in.
    private var page: UIViewController? {
        var controller: UIViewController? = parent
        while let current = controller, !(current.parent is UINavigationController) {
            controller = current.parent
        }
        return controller
    }

    private func apply() {
        guard let page, let bar = page.navigationController?.navigationBar else {
            return
        }
        let item = page.navigationItem
        guard let color else {
            // Only what this put there is taken away.
            if isApplied {
                item.standardAppearance = nil
                item.scrollEdgeAppearance = nil
                isApplied = false
            }
            return
        }
        item.standardAppearance = Self.titled(item.standardAppearance ?? bar.standardAppearance, in: color)
        item.scrollEdgeAppearance = Self.titled(
            item.scrollEdgeAppearance ?? bar.scrollEdgeAppearance ?? Self.transparent,
            in: color
        )
        isApplied = true
    }

    /// What a bar without an appearance of its own for it shows over the top of a page.
    private static var transparent: UINavigationBarAppearance {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        return appearance
    }

    private static func titled(_ base: UINavigationBarAppearance, in color: UIColor) -> UINavigationBarAppearance {
        let appearance = UINavigationBarAppearance(barAppearance: base)
        appearance.titleTextAttributes[.foregroundColor] = color
        appearance.largeTitleTextAttributes[.foregroundColor] = color
        if #available(iOS 26.0, *) {
            appearance.subtitleTextAttributes[.foregroundColor] = color
        }
        return appearance
    }
}
#endif
