// Models/Matchup.swift
import Foundation

struct Matchup: Codable, Identifiable {
    let id = UUID()
    let batter: Player
    let pitcher: Pitcher
    let historicalStats: HistoricalMatchup
    let recentPerformance: RecentPerformance
    let bullpenStats: BullpenStats
    let calculatedScore: MatchupScore
    
    private enum CodingKeys: String, CodingKey {
        case batter, pitcher, historicalStats, recentPerformance, bullpenStats, calculatedScore
    }
}

struct HistoricalMatchup: Codable {
    let atBats: Int
    let hits: Int
    let homeRuns: Int
    let battingAverage: Double
    let sluggingPercentage: Double
    
    /// At-bats needed before the history is trusted fully, in scoring and in warnings.
    static let fullConfidenceAtBats = 10
    
    /// True when there is some history, but too little to rely on.
    var hasFewAtBats: Bool {
        atBats > 0 && atBats < Self.fullConfidenceAtBats
    }
}

extension Matchup {
    static let defaultMatchup = Matchup(
        batter: Player(id: 0, name: "Unknown", team: "Unknown", position: "Unknown", battingAverage: 0, homeRuns: 0, rbi: 0, hits: 0, atBats: 0, games: 0),
        pitcher: Pitcher(id: 0, name: "Unknown", team: "Unknown", era: 0, wins: 0, losses: 0, strikeouts: 0, walks: 0, innings: 0, whip: 0),
        historicalStats: HistoricalMatchup(atBats: 0, hits: 0, homeRuns: 0, battingAverage: 0, sluggingPercentage: 0),
        recentPerformance: RecentPerformance(games: 0, hits: 0, atBats: 0, average: 0, gameLog: []),
        bullpenStats: BullpenStats(teamName: "Unknown", hitsAllowed: 0, inningsPitched: 0, era: 0, whip: 0, rank: 30, hitsPerNineInnings: 0),
        calculatedScore: MatchupScore(overallScore: 0, favorability: .neutral, components: ScoreComponents(historicalMatchupScore: 0, recentPerformanceScore: 0, seasonBattingScore: 0, pitcherEraScore: 0, bullpenScore: 0))
    )
}
