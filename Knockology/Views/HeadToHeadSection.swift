import SwiftUI

/// The batter's history against this pitcher.
struct HeadToHeadSection: View {
    let history: HistoricalMatchup
    let score: Double
    
    var body: some View {
        ScoreSection(
            title: "Head to head",
            summary: summary,
            score: score,
            weight: AppConstants.ScoreWeight.historicalMatchup,
            showsWarning: history.hasFewAtBats
        ) {
            if history.atBats > 0 {
                StatLine(title: "Hits", value: "\(history.hits) for \(history.atBats)")
                StatLine(title: "Home runs", value: history.homeRuns.formatted())
                StatLine(
                    title: "Slugging",
                    value: history.sluggingPercentage.averageText,
                    // Too few at-bats to call the number good or bad.
                    score: history.hasFewAtBats ? nil : StatScore.slugging(history.sluggingPercentage)
                )
            }
        }
    }
    
    private var summary: String {
        history.atBats == 0
            ? "Never faced this pitcher, counts as neutral"
            : history.battingAverage.averageText + (history.hasFewAtBats ? ", " : " ") + history.atBatsCaption
    }
}
