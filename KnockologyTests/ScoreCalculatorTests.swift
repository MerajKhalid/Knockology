import Testing
@testable import Knockology

struct ScoreCalculatorTests {
    private let tolerance = 0.01

    private func score(
        history: HistoricalMatchup = Fixtures.history(),
        recent: RecentPerformance = Fixtures.recent(hitsPerGame: nil),
        average: Double = 0.250,
        pitcher: Pitcher = Fixtures.pitcher(),
        bullpenRank: Int? = 15
    ) -> MatchupScore {
        ScoreCalculator().calculateMatchupScore(
            historicalStats: history,
            recentPerformance: recent,
            seasonBattingAverage: average,
            pitcher: pitcher,
            bullpenStats: bullpenRank.map { Fixtures.bullpen(rank: $0) }
        )
    }

    @Test(arguments: [
        (0, 0.0, 0.0, 50.0),        // no history is neutral
        (10, 0.200, 0.200, 11.6),   // a low average still earns a little
        (10, 0.300, 0.500, 37.29),
        (5, 0.300, 0.500, 43.64),   // half the at-bats needed: halfway to neutral
        (1, 1.000, 4.000, 55.0),    // one lucky hit barely moves the score
        (10, 0.600, 1.200, 100.0)   // never above 100
    ])
    func historicalScore(atBats: Int, average: Double, slugging: Double, expected: Double) {
        let result = score(history: Fixtures.history(atBats: atBats, average: average, slugging: slugging))
        #expect(abs(result.components.historicalMatchupScore - expected) < tolerance)
    }

    @Test(arguments: [(0, false), (1, true), (9, true), (10, false)])
    func warnsOnlyForSmallHistory(atBats: Int, expected: Bool) {
        #expect(Fixtures.history(atBats: atBats).hasFewAtBats == expected)
    }

    @Test(arguments: [(0.200, 20.0), (0.250, 50.0), (0.290, 70.0), (0.333, 90.0), (0.350, 95.0), (0.420, 100.0)])
    func seasonBattingScore(average: Double, expected: Double) {
        #expect(abs(score(average: average).components.seasonBattingScore - expected) < tolerance)
    }

    @Test(arguments: [
        (6.0, 1.5, 100.0),
        (1.0, 0.8, 9.0),
        (3.5, 1.15, 54.5)
    ])
    func pitcherScore(era: Double, whip: Double, expected: Double) {
        #expect(abs(score(pitcher: Fixtures.pitcher(era: era, whip: whip)).components.pitcherEraScore - expected) < tolerance)
    }

    @Test func missingPitcherStatsAreNeutral() {
        let components = score(pitcher: Fixtures.pitcher(era: nil, whip: nil), bullpenRank: 30).components
        #expect(components.pitcherEraScore == 50)
    }

    @Test(arguments: [(1, 5.0), (30, 100.0)])
    func bullpenScore(rank: Int, expected: Double) {
        #expect(abs(score(bullpenRank: rank).components.bullpenScore - expected) < tolerance)
    }

    @Test func recentScoreIsShareOfGamesWithAHit() {
        #expect(abs(score(recent: Fixtures.recent(hitsPerGame: [2, 0, 1])).components.recentPerformanceScore - 66.67) < tolerance)
        #expect(score(recent: Fixtures.recent(hitsPerGame: nil)).components.recentPerformanceScore == 50)
        #expect(score(recent: Fixtures.recent(hitsPerGame: [])).components.recentPerformanceScore == 50)
    }

    @Test func overallScoreUsesComponentWeights() {
        let result = score(pitcher: Fixtures.pitcher(era: 1, whip: 0.8), bullpenRank: 1)
        // 50×.50 + 50×.15 + 50×.15 + 9×.15 + 5×.05
        #expect(abs(result.overallScore - 41.6) < tolerance)
        #expect(result.favorability == .neutral)
    }

    @Test func extremesMapToOuterFavorabilityLevels() {
        let best = score(
            history: Fixtures.history(atBats: 10, average: 0.600, slugging: 1.2),
            recent: Fixtures.recent(hitsPerGame: [1, 1]),
            average: 0.350,
            pitcher: Fixtures.pitcher(era: 6, whip: 1.5),
            bullpenRank: 30
        )
        let worst = score(
            history: Fixtures.history(atBats: 10, average: 0.100, slugging: 0.100),
            recent: Fixtures.recent(hitsPerGame: [0, 0]),
            average: 0.200,
            pitcher: Fixtures.pitcher(era: 1, whip: 0.8),
            bullpenRank: 1
        )
        #expect(best.favorability == .veryFavorable)
        #expect(worst.favorability == .veryUnfavorable)
    }
}
