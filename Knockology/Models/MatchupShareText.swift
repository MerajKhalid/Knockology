// Models/MatchupShareText.swift
import Foundation

extension Matchup {
    var shareText: String {
        let score = calculatedScore.overallScore.formatted(.number.precision(.fractionLength(0)))
        
        return """
        \(batter.name) (\(batter.team)) vs \(pitcher.name) (\(pitcher.team))
        
        Score: \(score) out of 100, \(calculatedScore.favorability.label.lowercased())
        Against this pitcher: \(historicalStats.hits) for \(historicalStats.atBats)
        Recent average: \(recentPerformance.average.averageText)
        Pitcher ERA: \(pitcher.era.statText())
        
        From Knockology
        """
    }
}
