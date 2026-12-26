// Utilities/ScoreCalculator.swift
import Foundation

struct ScoreCalculator {
    /// Used when a stat is missing.
    private let neutralScore = 50.0
    
    func calculateMatchupScore(
        historicalStats: HistoricalMatchup,
        recentPerformance: RecentPerformance,
        seasonBattingAverage: Double,
        pitcher: Pitcher,
        bullpenStats: BullpenStats?
    ) -> MatchupScore {
        
        let components = ScoreComponents(
            historicalMatchupScore: calculateHistoricalScore(historicalStats),
            recentPerformanceScore: calculateRecentPerformanceScore(recentPerformance),
            seasonBattingScore: calculateSeasonBattingScore(seasonBattingAverage),
            pitcherEraScore: calculatePitcherScore(pitcher),
            bullpenScore: calculateBullpenScore(bullpenStats)
        )
        
        let overallScore = calculateOverallScore(components)
        let favorability = determineFavorability(overallScore)
        
        return MatchupScore(
            overallScore: overallScore,
            favorability: favorability,
            components: components
        )
    }
    
    private func calculateHistoricalScore(_ stats: HistoricalMatchup) -> Double {
        guard stats.atBats > 0 else { return neutralScore }
        
        let avgScore: Double
        if stats.battingAverage < 0.250 {
            // Linear scale from .000 (0 points) to .250 (10 points)
            avgScore = (stats.battingAverage / 0.250) * 10
        } else if stats.battingAverage < 0.280 {
            // Linear scale from .250 (10 points) to .280 (25 points)
            avgScore = 10 + ((stats.battingAverage - 0.250) / 0.030) * 15
        } else if stats.battingAverage < 0.500 {
            // Linear scale from .280 (25 points) to .499 (100 points)
            avgScore = 25 + ((stats.battingAverage - 0.280) / 0.219) * 75
        } else {
            // Bonus points for .500+, up to 15
            avgScore = 100 + min((stats.battingAverage - 0.500) * 100, 15)
        }
        let slugScore = min(stats.sluggingPercentage * 100, 100)
        let baseScore = min(avgScore * 0.7 + slugScore * 0.3, 100)
        
        // Few at-bats say little, so they move the score only part of the way from neutral.
        let confidence = min(1, Double(stats.atBats) / Double(HistoricalMatchup.fullConfidenceAtBats))
        return neutralScore + (baseScore - neutralScore) * confidence
    }
    
    private func calculatePitcherScore(_ pitcher: Pitcher) -> Double {
        guard let era = pitcher.era, let whip = pitcher.whip else { return neutralScore }
        
        // Linear scaling with floor and cap
        // ERA 6.0+ = 100 points (cap), ERA 1.0 = 5 points (floor)
        let eraScore: Double
        if era >= 6.0 {
            eraScore = 100 // Cap for very poor pitchers
        } else if era <= 1.0 {
            eraScore = 5 // Floor for elite pitchers
        } else {
            // Linear scale from 1.0 ERA (5 points) to 6.0 ERA (100 points)
            eraScore = 5 + ((era - 1.0) / 5.0) * 95
        }
        // Higher WHIP is better for batter (worse pitcher control)
        // WHIP 0.8 = 15 points, WHIP 1.5 = 100 points
        let whipScore: Double
        if whip >= 1.5 {
            whipScore = 100 // Very poor control
        } else if whip <= 0.8 {
            whipScore = 15 // Elite control
        } else {
            // Linear scale from 0.8 WHIP (15 points) to 1.5 WHIP (100 points)
            whipScore = 15 + ((whip - 0.8) / 0.7) * 85
        }
        
        return (eraScore * 0.6 + whipScore * 0.4)
    }
    
    private func calculateBullpenScore(_ bullpen: BullpenStats?) -> Double {
        guard let bullpen else { return neutralScore }
        
        // Linear scaling: worse bullpen rank = higher score for batter
        // Rank 1 (best bullpen) = 5 points, Rank 30 (worst bullpen) = 100 points
        let minScore = 5.0   // Best bullpen (Rank 1)
        let maxScore = 100.0 // Worst bullpen (Rank 30)
        
        // Linear interpolation: as rank increases (worse bullpen), score increases
        return minScore + ((Double(bullpen.rank - 1) / 29.0) * (maxScore - minScore))
    }
    
    
    private func calculateRecentPerformanceScore(_ performance: RecentPerformance) -> Double {
        guard let gameLog = performance.gameLog, !gameLog.isEmpty else {
            return neutralScore
        }
        
        // Count games where player got at least 1 hit
        let gamesWithHits = gameLog.filter { $0.hits > 0 }.count
        let totalGames = gameLog.count
        
        // Convert to percentage and scale to 100
        let hitGamePercentage = Double(gamesWithHits) / Double(totalGames)
        let score = hitGamePercentage * 100
        return min(score, 100) // Cap at 100
    }

    private func calculateSeasonBattingScore(_ battingAverage: Double) -> Double {
        let score: Double
        if battingAverage >= 0.350 {
            // Slow increase above .350, capped at 100
            score = min(95 + ((battingAverage - 0.350) / 0.010) * 1, 100) // 1 point per .010 increase, cap at 100
        } else if battingAverage >= 0.333 {
            // Linear scale from .333 (90 points) to .350 (95 points)
            score = 90 + ((battingAverage - 0.333) / 0.017) * 5
        } else if battingAverage >= 0.310 {
            // Linear scale from .310 (80 points) to .333 (90 points)
            score = 80 + ((battingAverage - 0.310) / 0.023) * 10
        } else if battingAverage >= 0.290 {
            // Linear scale from .290 (70 points) to .310 (80 points)
            score = 70 + ((battingAverage - 0.290) / 0.020) * 10
        } else if battingAverage >= 0.270 {
            // Linear scale from .270 (60 points) to .290 (70 points)
            score = 60 + ((battingAverage - 0.270) / 0.020) * 10
        } else if battingAverage >= 0.250 {
            // Linear scale from .250 (50 points) to .270 (60 points)
            score = 50 + ((battingAverage - 0.250) / 0.020) * 10
        } else if battingAverage >= 0.230 {
            // Linear scale from .230 (40 points) to .250 (50 points)
            score = 40 + ((battingAverage - 0.230) / 0.020) * 10
        } else if battingAverage >= 0.210 {
            // Linear scale from .210 (30 points) to .230 (40 points)
            score = 30 + ((battingAverage - 0.210) / 0.020) * 10
        } else {
            score = 20 // Very poor
        }
        
        return score
    }
    
    private func calculateOverallScore(_ components: ScoreComponents) -> Double {
        typealias Weight = AppConstants.ScoreWeight
        
        return components.historicalMatchupScore * Weight.historicalMatchup
            + components.recentPerformanceScore * Weight.recentPerformance
            + components.seasonBattingScore * Weight.seasonBatting
            + components.pitcherEraScore * Weight.pitcherERA
            + components.bullpenScore * Weight.bullpen
    }
    
    private func determineFavorability(_ score: Double) -> MatchupScore.Favorability {
        switch score {
        case 80...:
            return .veryFavorable
        case 65..<80:
            return .favorable
        case 35..<65:
            return .neutral
        case 20..<35:
            return .unfavorable
        default:
            return .veryUnfavorable
        }
    }
}
