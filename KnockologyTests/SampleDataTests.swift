import Testing
@testable import Knockology

@MainActor
struct SampleDataTests {
    @Test func coversEveryScoreLevelWithDefaultFilters() {
        let visible = SampleData.matchups.filter { $0.historicalStats.atBats >= AppConstants.minimumAtBatsDefault }
        let levels = Set(visible.map(\.calculatedScore.favorability.rawValue))
        #expect(levels.count == 5)
    }

    @Test func includesMissingDataCases() {
        #expect(SampleData.matchups.contains { $0.pitcher.era == nil })
        #expect(SampleData.matchups.contains { $0.historicalStats.atBats == 0 })
        #expect(SampleData.matchups.contains { $0.recentPerformance.gameLog?.isEmpty == true })
    }

    @Test func playersAreLabeledAndCannotMatchRealIDs() {
        #expect(SampleData.matchups.allSatisfy { $0.batter.name.hasPrefix("Sample ") && $0.batter.id < 0 })
        #expect(SampleData.matchups.allSatisfy { $0.pitcher.name.hasPrefix("Sample ") && $0.pitcher.id < 0 })
    }

    @Test func loadingInSampleModeShowsLabeledMatchups() {
        let viewModel = MatchupListViewModel(dataManager: DataManager(alwaysUseSampleData: true))
        viewModel.dataManager.loadTodaysMatchups()
        #expect(viewModel.matchups.count == SampleData.matchups.count)
        #expect(viewModel.isShowingSampleData)
        #expect(!viewModel.isLoading)
    }
}
