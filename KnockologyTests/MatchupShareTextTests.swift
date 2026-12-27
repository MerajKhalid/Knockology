import Testing
@testable import Knockology

@MainActor
struct MatchupShareTextTests {
    @Test func describesTheMatchupInPlainText() {
        let text = Fixtures.matchup(name: "Best", score: 92).shareText
        #expect(text.hasPrefix("Best ("))
        #expect(text.contains("Score: 92 out of 100, "))
        #expect(text.hasSuffix("From Knockology"))
        #expect(!text.unicodeScalars.contains { $0.properties.isEmojiPresentation })
    }
}
