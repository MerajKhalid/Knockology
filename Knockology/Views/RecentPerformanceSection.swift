import SwiftUI

struct RecentPerformanceSection: View {
    let recent: RecentPerformance
    let score: Double
    
    var body: some View {
        ScoreSection(
            title: "Recent performance",
            summary: summary,
            score: score,
            weight: AppConstants.ScoreWeight.recentPerformance
        ) {
            if !hitsPerGame.isEmpty {
                HitsChart(hitsPerGame: hitsPerGame)
                    .padding(.bottom, 8)
                StatLine(title: "Average", value: recent.average.averageText, score: StatScore.seasonAverage(recent.average))
                StatLine(title: "Hits", value: "\(recent.hits) for \(recent.atBats)")
            }
        }
    }
    
    private var hitsPerGame: [Int] {
        (recent.gameLog ?? []).map(\.hits)
    }
    
    private var summary: String {
        let games = hitsPerGame.count
        guard games > 0 else { return "No recent games, counts as neutral" }
        return "Hit in \(hitsPerGame.count { $0 > 0 }) of \(games) \(games == 1 ? "game" : "games")"
    }
}
