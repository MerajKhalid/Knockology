// Services/SampleData.swift
import Foundation

/// Made-up games for the off-season, previews, and tests. Players are fictional;
/// scores come from the real `ScoreCalculator`.
enum SampleData {
    /// UserDefaults key. Also works as a launch argument: `-useSampleData YES`.
    static let enabledKey = "useSampleData"

    static var isEnabled: Bool {
        UserDefaults.standard.bool(forKey: enabledKey)
    }

    static let matchups: [Matchup] = {
        let hittable = pitcher(id: 1, name: "Sample Walt Berger", team: "Colorado Rockies", era: 5.62, whip: 1.48, innings: 118)
        let average = pitcher(id: 2, name: "Sample Theo Lindqvist", team: "Chicago Cubs", era: 4.05, whip: 1.27, innings: 141)
        let ace = pitcher(id: 3, name: "Sample Andre Fontaine", team: "Seattle Mariners", era: 1.92, whip: 0.91, innings: 172)
        // The app currently stores missing pitching stats as zeros.
        let missingStats = pitcher(id: 4, name: "Sample Rookie Starter", team: "Boston Red Sox", era: 0, whip: 0, innings: 0)

        return [
            // Colorado at Chicago
            matchup(id: 11, name: "Sample Marcus Bell", team: "Chicago Cubs", position: "RF", average: 0.318,
                    history: (25, 12, 4, 1.040), recentHits: [2, 1, 3, 1, 0, 2, 1, 1, 2, 1], pitcher: hittable, bullpenRank: 28),
            matchup(id: 12, name: "Sample Eli Navarro", team: "Chicago Cubs", position: "2B", average: 0.291,
                    history: (20, 8, 1, 0.700), recentHits: [1, 0, 2, 1, 1, 0, 1, 2, 1, 1], pitcher: hittable, bullpenRank: 28),
            matchup(id: 13, name: "Sample No History", team: "Chicago Cubs", position: "CF", average: 0.274,
                    history: (0, 0, 0, 0), recentHits: [1, 1, 0, 2, 0, 1, 1, 0, 1, 0], pitcher: hittable, bullpenRank: 28),
            matchup(id: 14, name: "Sample Jonah Pratt", team: "Colorado Rockies", position: "1B", average: 0.262,
                    history: (20, 6, 1, 0.450), recentHits: [0, 1, 1, 0, 2, 1, 0, 1, 1, 0], pitcher: average, bullpenRank: 14),
            matchup(id: 15, name: "Sample Small Sample", team: "Colorado Rockies", position: "C", average: 0.248,
                    history: (3, 2, 0, 0.667), recentHits: [1, 0, 0, 1, 1, 0, 0, 1, 0, 1], pitcher: average, bullpenRank: 14),
            // Seattle at Boston
            matchup(id: 16, name: "Sample Victor Hale", team: "Boston Red Sox", position: "SS", average: 0.243,
                    history: (14, 3, 0, 0.286), recentHits: [1, 0, 1, 2, 0, 1, 1, 0, 1, 0], pitcher: ace, bullpenRank: 2),
            matchup(id: 17, name: "Sample Owen Castillo", team: "Boston Red Sox", position: "LF", average: 0.205,
                    history: (12, 1, 0, 0.083), recentHits: [0, 0, 1, 0, 0, 0, 0, 1, 0, 0], pitcher: ace, bullpenRank: 2),
            matchup(id: 18, name: "Sample Faces Missing ERA", team: "Seattle Mariners", position: "3B", average: 0.285,
                    history: (6, 2, 0, 0.500), recentHits: [1, 1, 0, 1, 0, 2, 1, 0, 1, 1], pitcher: missingStats, bullpenRank: 19),
            matchup(id: 19, name: "Sample No Recent Games", team: "Seattle Mariners", position: "DH", average: 0.301,
                    history: (0, 0, 0, 0), recentHits: [], pitcher: missingStats, bullpenRank: 19)
        ]
    }()

    private static func pitcher(id: Int, name: String, team: String, era: Double, whip: Double, innings: Double) -> Pitcher {
        Pitcher(
            id: -id, // negative so it can never match a real MLB player
            name: name,
            team: team,
            era: era,
            wins: Int(innings / 16),
            losses: Int(innings / 20),
            strikeouts: Int(innings * 0.95),
            walks: Int(innings * 0.3),
            innings: innings,
            whip: whip
        )
    }

    private static func matchup(
        id: Int,
        name: String,
        team: String,
        position: String,
        average: Double,
        history: (atBats: Int, hits: Int, homeRuns: Int, slugging: Double),
        recentHits: [Int],
        pitcher: Pitcher,
        bullpenRank: Int
    ) -> Matchup {
        let atBats = 440
        let batter = Player(
            id: -id,
            name: name,
            team: team,
            position: position,
            battingAverage: average,
            homeRuns: 18,
            rbi: 64,
            hits: Int((Double(atBats) * average).rounded()),
            atBats: atBats,
            games: 118
        )
        let historical = HistoricalMatchup(
            atBats: history.atBats,
            hits: history.hits,
            homeRuns: history.homeRuns,
            battingAverage: history.atBats > 0 ? Double(history.hits) / Double(history.atBats) : 0,
            sluggingPercentage: history.slugging
        )
        let recentAtBats = recentHits.count * 4
        let totalRecentHits = recentHits.reduce(0, +)
        let recent = RecentPerformance(
            games: recentHits.count,
            hits: totalRecentHits,
            atBats: recentAtBats,
            average: recentAtBats > 0 ? Double(totalRecentHits) / Double(recentAtBats) : 0,
            gameLog: recentHits.map { GamePerformance(atBats: 4, hits: $0) }
        )
        let bullpenHits = 380 + bullpenRank * 5
        let bullpen = BullpenStats(
            teamName: pitcher.team,
            hitsAllowed: bullpenHits,
            inningsPitched: 500,
            era: 3 + Double(bullpenRank) * 0.07,
            whip: 1.1 + Double(bullpenRank) * 0.013,
            rank: bullpenRank,
            hitsPerNineInnings: Double(bullpenHits) * 9 / 500
        )
        return Matchup(
            batter: batter,
            pitcher: pitcher,
            historicalStats: historical,
            recentPerformance: recent,
            bullpenStats: bullpen,
            calculatedScore: ScoreCalculator().calculateMatchupScore(
                historicalStats: historical,
                recentPerformance: recent,
                seasonBattingAverage: average,
                pitcher: pitcher,
                bullpenStats: bullpen
            )
        )
    }
}
