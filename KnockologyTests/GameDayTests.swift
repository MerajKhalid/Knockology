import Foundation
import Testing
@testable import Knockology

struct GameDayTests {
    @Test func readsOverrideDate() throws {
        let date = try #require(GameDay.date(from: "2026-07-04"))
        let parts = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: date)
        #expect(parts.year == 2026 && parts.month == 7 && parts.day == 4)
    }

    @Test func ignoresUnreadableOverride() {
        #expect(GameDay.date(from: "yesterday") == nil)
    }

    @Test func isTodayWithoutOverride() {
        #expect(Calendar.current.isDateInToday(GameDay.current))
    }
}
