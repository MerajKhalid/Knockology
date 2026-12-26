import Foundation
import Testing
@testable import Knockology

/// The MLB API sends rates as strings ("3.21", ".287") and uses "-.--" when there is no value.
struct APIDecodingTests {
    private func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
        try JSONDecoder().decode(type, from: Data(json.utf8))
    }

    @Test func pitcherStatsAcceptStringsAndNumbers() throws {
        let strings = try decode(PitcherStats.self, #"{"era":"3.21","whip":"1.05","inningsPitched":"101.2","wins":7}"#)
        let numbers = try decode(PitcherStats.self, #"{"era":3.21,"whip":1.05,"inningsPitched":101.2,"wins":7}"#)
        for stats in [strings, numbers] {
            #expect(stats.era == 3.21)
            #expect(stats.whip == 1.05)
            #expect(stats.inningsPitched == 101.2)
            #expect(stats.wins == 7)
            #expect(stats.losses == 0)
        }
    }

    @Test func missingPitcherRatesBecomeZero() throws {
        let stats = try decode(PitcherStats.self, #"{"era":"-.--","whip":"-"}"#)
        #expect(stats.era == 0)
        #expect(stats.whip == 0)
        #expect(stats.inningsPitched == 0)
    }

    @Test func battingAverageAcceptsLeadingDot() throws {
        let stats = try decode(BattingStats.self, #"{"avg":".287","atBats":400,"hits":115}"#)
        #expect(stats.avg == 0.287)
        #expect(stats.atBats == 400)
        #expect(stats.homeRuns == 0)
    }

    @Test func teamPitchingAcceptsMixedTypes() throws {
        let stats = try decode(TeamPitchingStats.self, #"{"era":"4.33","whip":"1.30","hits":1350,"inningsPitched":"1430.0","hitsPer9Inn":"8.50"}"#)
        #expect(stats.era == 4.33)
        #expect(stats.hits == 1350)
        #expect(stats.inningsPitched == 1430)
        #expect(stats.hitsPerNineInnings == 8.5)
    }

    @Test func scheduleAllowsUnannouncedPitcher() throws {
        let json = #"""
        {"dates":[{"games":[{"gamePk":1,"status":{"statusCode":"S","detailedState":"Scheduled"},
        "teams":{"away":{"team":{"id":1,"name":"A"},"probablePitcher":{"id":9,"fullName":"P"}},
        "home":{"team":{"id":2,"name":"B"}}}}]}]}
        """#
        let game = try #require(try decode(MLBScheduleResponse.self, json).dates.first?.games.first)
        #expect(game.teams.away.probablePitcher?.id == 9)
        #expect(game.teams.home.probablePitcher == nil)
    }

    @Test func batterWithNoHistoryHasEmptySplits() throws {
        let batter = try decode(BatterInfo.self, #"{"id":1,"fullName":"B","stats":[{"type":{"displayName":"vsPlayerTotal"},"splits":[]}]}"#)
        #expect(batter.splits(.careerVersusPitcher).isEmpty)
        #expect(batter.splits(.gameLog).isEmpty)
    }
}
