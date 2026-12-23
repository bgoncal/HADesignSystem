#if os(iOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing
import UIKit

/// Whose font the text of a system list is in under a theme that scales type.
@MainActor
struct HAInsetListFontTests {
    private final class Fonts {
        var found: [String: Font?] = [:]
    }

    /// Notes the font around it, `nil` where it is the system's to choose.
    private struct Probe: View {
        @Environment(\.font) private var font
        let name: String
        let fonts: Fonts

        var body: some View {
            fonts.found[name] = .some(font)
            return Text(verbatim: name)
        }
    }

    private static let black = HAThemeRGBA(red: 0, green: 0, blue: 0)

    private func fonts(@ViewBuilder of content: (Fonts) -> some View) -> [String: Font?] {
        let metrics = HAThemeMetrics(numbers: ["ha-font-size-scale": 1.5])
        let palette = HAThemePalette(
            id: "large type",
            light: ["primary-text-color": Self.black],
            dark: [:],
            lightMetrics: metrics,
            darkMetrics: metrics,
            lightOwn: ["primary-text-color"]
        )
        let fonts = Fonts()
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
        let root = content(fonts)
            .environment(\.haThemePalette, palette)
            .environment(\.colorScheme, .light)
        window.rootViewController = UIHostingController(rootView: root)
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.2))
        window.isHidden = true
        return fonts.found
    }

    @Test func theHeaderOfASectionIsInTheSystemsFontAndAValueInTheThemes() throws {
        let found = fonts { fonts in
            HAInsetList {
                Section {
                    LabeledContent {
                        Probe(name: "value", fonts: fonts)
                    } label: {
                        Probe(name: "label", fonts: fonts)
                    }
                } header: {
                    Probe(name: "header", fonts: fonts)
                }
            }
        }
        let plain = fonts { fonts in
            List {
                Section {
                    EmptyView()
                } header: {
                    Probe(name: "header", fonts: fonts)
                }
            }
            .listStyle(.insetGrouped)
        }

        #expect(try #require(found["header"]) == #require(plain["header"]))
        #expect(try #require(found["label"]) != nil)
        #expect(try #require(found["value"]) != nil)
    }

    @Test func whatIsPresentedOverAThemedSurfaceIsInTheSystemsFont() throws {
        let found = fonts { fonts in
            VStack {
                Probe(name: "themed", fonts: fonts)
                Probe(name: "system", fonts: fonts)
                    .haSystemText()
                Probe(name: "named", fonts: fonts)
                    .haSystemText()
                    .font(.caption)
            }
            .haThemedText()
        }

        #expect(try #require(found["themed"]) != nil)
        #expect(try #require(found["system"]) == nil)
        #expect(try #require(found["named"]) == .caption)
    }
}
#endif
