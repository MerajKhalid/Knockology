// Models/MatchupScore.swift
import Foundation

struct MatchupScore: Codable, Hashable {
    let overallScore: Double // 0-100 scale
    let favorability: Favorability
    let components: ScoreComponents
    
    enum Favorability: String, Codable, CaseIterable {
        case veryFavorable = "Very Favorable"
        case favorable = "Favorable"
        case neutral = "Neutral"
        case unfavorable = "Unfavorable"
        case veryUnfavorable = "Very Unfavorable"
        
        /// How the level is written on screen. Raw values are saved with matchups, so they can't change.
        var label: String {
            switch self {
            case .veryFavorable: "Very favorable"
            case .favorable: "Favorable"
            case .neutral: "Neutral"
            case .unfavorable: "Unfavorable"
            case .veryUnfavorable: "Very unfavorable"
            }
        }
        
        var color: String {
            switch self {
            case .veryFavorable: return "green"
            case .favorable: return "lightGreen"
            case .neutral: return "yellow"
            case .unfavorable: return "orange"
            case .veryUnfavorable: return "red"
            }
        }
    }
}

struct ScoreComponents: Codable, Hashable {
    let historicalMatchupScore: Double
    let recentPerformanceScore: Double  // New: games with hits out of 10
    let seasonBattingScore: Double      // New: overall season batting average
    let pitcherEraScore: Double
    let bullpenScore: Double
}
