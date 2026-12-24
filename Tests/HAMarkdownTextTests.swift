#if !os(watchOS)
@testable import HADesignSystemKit
import Testing

@Suite("Markdown text")
struct HAMarkdownTextTests {
    @Test("A numbered list keeps its own numbers", arguments: [
        ("1. a\n2. b\n3. c", [1, 2, 3]),
        ("5. a\n6. b", [5, 6]),
        ("1. a\n1. b\n1. c", [1, 2, 3]),
    ])
    func numbers(markdown: String, expected: [Int]) throws {
        guard case let .list(_, items) = try #require(HAMarkdownParser.parse(markdown).first) else {
            Issue.record("Not a list")
            return
        }
        let numbers = items.indices.map { HAMarkdownText.number(of: items[$0], at: $0, in: items) }
        #expect(numbers == expected)
    }
}
#endif
