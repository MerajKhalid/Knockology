// Utilities/AppConstants.swift
import Foundation

enum AppConstants {
    static let minimumAtBatsDefault = 5
    static let highScoreThreshold: Double = 80.0
    static let recentGameCount = 10
    /// Seconds before matchups are downloaded again when a screen appears.
    static let matchupLifetime: TimeInterval = 300
    /// Averages above this are highlighted in green.
    static let goodBattingAverage = 0.300
    
    /// Share of the overall score each component counts for; adds up to 1.
    enum ScoreWeight {
        static let historicalMatchup = 0.50
        static let recentPerformance = 0.15
        static let seasonBatting = 0.15
        static let pitcherERA = 0.15
        static let bullpen = 0.05
    }
}
