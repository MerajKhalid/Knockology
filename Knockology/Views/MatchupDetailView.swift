import SwiftUI

struct MatchupDetailView: View {
    let matchup: Matchup
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                MatchupPlate(matchup: matchup)
                
                VStack(spacing: 0) {
                    if history.hasFewAtBats {
                        FewAtBatsWarning(atBats: history.atBats, style: .detailed)
                    }
                    
                    HeadToHeadSection(history: history, score: components.historicalMatchupScore)
                    RecentPerformanceSection(recent: matchup.recentPerformance, score: components.recentPerformanceScore)
                    ScoreSection(
                        title: "Season average",
                        summary: "\(matchup.batter.battingAverage.averageText) this season",
                        score: components.seasonBattingScore,
                        weight: AppConstants.ScoreWeight.seasonBatting
                    )
                    PitcherSection(pitcher: matchup.pitcher, score: components.pitcherEraScore)
                    BullpenSection(bullpen: matchup.bullpenStats, score: components.bullpenScore)
                }
                .padding(.horizontal, AppStyle.margin)
                .padding(.vertical, 8)
            }
        }
        .background(.appBackground)
        // Not shown, because the header has the names. Kept short so the back button has room for its title.
        .navigationTitle("Matchup")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(removing: .title)
        // The bar continues the header's color, with dark buttons and status bar in both appearances.
        // Drawn here because the bar's own background adds a line below it.
        .safeAreaInset(edge: .top, spacing: 0) {
            Color.clear
                .frame(height: 0)
                .background(.scoreFill(matchup.calculatedScore.overallScore), ignoresSafeAreaEdges: .top)
        }
        .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: matchup.shareText)
                    .tint(.onScore)
            }
        }
    }
    
    private var history: HistoricalMatchup { matchup.historicalStats }
    private var components: ScoreComponents { matchup.calculatedScore.components }
}

#Preview("Sample data") {
    NavigationStack {
        MatchupDetailView(matchup: SampleData.matchups[0])
    }
}

#Preview("Few at-bats, missing stats") {
    NavigationStack {
        MatchupDetailView(matchup: SampleData.matchups[7])
    }
}
