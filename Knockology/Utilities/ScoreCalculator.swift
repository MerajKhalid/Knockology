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
            seasonBattingScore: StatScore.seasonAverage(seasonBattingAverage),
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
        
        let avgScore = StatScore.averageVersusPitcher(stats.battingAverage)
        let slugScore = StatScore.slugging(stats.sluggingPercentage)
        let baseScore = min(avgScore * 0.7 + slugScore * 0.3, 100)
        
        // Few at-bats say little, so they move the score only part of the way from neutral.
        let confidence = min(1, Double(stats.atBats) / Double(HistoricalMatchup.fullConfidenceAtBats))
        return neutralScore + (baseScore - neutralScore) * confidence
    }
    
    private func calculatePitcherScore(_ pitcher: Pitcher) -> Double {
        guard let era = pitcher.era, let whip = pitcher.whip else { return neutralScore }
        
        return StatScore.era(era) * 0.6 + StatScore.whip(whip) * 0.4
    }
    
    private func calculateBullpenScore(_ bullpen: BullpenStats?) -> Double {
        guard let bullpen else { return neutralScore }
        
        return StatScore.bullpenRank(bullpen.rank)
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
