import Foundation
@testable import Knockology

/// Builders with sensible defaults, so each test states only the values it cares about.
enum Fixtures {
    static func pitcher(era: Double? = 4.0, whip: Double? = 1.2) -> Pitcher {
        Pitcher(id: 2, name: "Pitcher", team: "Away", era: era, wins: 5, losses: 5, strikeouts: 90, walks: 30, innings: 100, whip: whip)
    }

    static func history(atBats: Int = 0, average: Double = 0, slugging: Double = 0) -> HistoricalMatchup {
        HistoricalMatchup(atBats: atBats, hits: Int((Double(atBats) * average).rounded()), homeRuns: 0, battingAverage: average, sluggingPercentage: slugging)
    }

    static func recent(hitsPerGame: [Int]?, average: Double = 0) -> RecentPerformance {
        RecentPerformance(
            games: hitsPerGame?.count ?? 0,
            hits: hitsPerGame?.reduce(0, +) ?? 0,
            atBats: (hitsPerGame?.count ?? 0) * 4,
            average: average,
            gameLog: hitsPerGame?.map { GamePerformance(atBats: 4, hits: $0) }
        )
    }

    static func bullpen(rank: Int = 15) -> BullpenStats {
        BullpenStats(teamName: "Away", hitsAllowed: 400, inningsPitched: 500, era: 4, whip: 1.3, rank: rank, hitsPerNineInnings: 9)
    }

    static func matchup(
        name: String,
        score: Double = 50,
        favorability: MatchupScore.Favorability = .neutral,
        historyAtBats: Int = 10,
        historyAverage: Double = 0.250,
        battingAverage: Double = 0.250,
        recentAverage: Double = 0.250,
        era: Double? = 4.0
    ) -> Matchup {
        Matchup(
            batter: Player(id: 1, name: name, team: "Home", position: "OF", battingAverage: battingAverage, homeRuns: 10, rbi: 30, hits: 50, atBats: 200, games: 50),
            pitcher: pitcher(era: era),
            historicalStats: history(atBats: historyAtBats, average: historyAverage),
            recentPerformance: recent(hitsPerGame: [1], average: recentAverage),
            bullpenStats: bullpen(),
            calculatedScore: MatchupScore(
                overallScore: score,
                favorability: favorability,
                components: ScoreComponents(historicalMatchupScore: 0, recentPerformanceScore: 0, seasonBattingScore: 0, pitcherEraScore: 0, bullpenScore: 0)
            )
        )
    }
}
