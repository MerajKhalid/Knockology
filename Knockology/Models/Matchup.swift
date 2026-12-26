// Models/Matchup.swift
import Foundation

struct Matchup: Codable, Hashable, Identifiable {
    /// The same after every refresh, so lists keep their place.
    var id: String { "\(batter.id)-\(pitcher.id)" }
    let batter: Player
    let pitcher: Pitcher
    let historicalStats: HistoricalMatchup
    let recentPerformance: RecentPerformance
    /// Nil when bullpen stats could not be loaded.
    let bullpenStats: BullpenStats?
    let calculatedScore: MatchupScore
    
    private enum CodingKeys: String, CodingKey {
        case batter, pitcher, historicalStats, recentPerformance, bullpenStats, calculatedScore
    }
}

struct HistoricalMatchup: Codable, Hashable {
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
