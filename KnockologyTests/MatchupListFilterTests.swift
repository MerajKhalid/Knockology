import Testing
@testable import Knockology

@MainActor
struct MatchupListFilterTests {
    private func viewModel(_ matchups: [Matchup]) -> MatchupListViewModel {
        let dataManager = DataManager(alwaysUseSampleData: true)
        dataManager.matchups = matchups
        let viewModel = MatchupListViewModel(dataManager: dataManager)
        return viewModel
    }

    private func names(_ viewModel: MatchupListViewModel) -> [String] {
        viewModel.filteredMatchups.map(\.batter.name)
    }

    @Test func hidesBattersBelowMinimumAtBats() {
        let viewModel = viewModel([
            Fixtures.matchup(name: "Four", historyAtBats: 4),
            Fixtures.matchup(name: "Five", historyAtBats: 5)
        ])
        #expect(names(viewModel) == ["Five"])
        viewModel.minAtBats = 0
        #expect(names(viewModel).count == 2)
    }

    @Test func filtersByAnyMixOfLevels() {
        let viewModel = viewModel([
            Fixtures.matchup(name: "Good", favorability: .favorable),
            Fixtures.matchup(name: "Middle", favorability: .neutral),
            Fixtures.matchup(name: "Bad", favorability: .unfavorable)
        ])
        #expect(names(viewModel).count == 3)
        viewModel.toggle(.unfavorable)
        #expect(Set(names(viewModel)) == ["Good", "Middle"])
        viewModel.toggle(.neutral)
        #expect(names(viewModel) == ["Good"])
        viewModel.toggle(.neutral)
        #expect(Set(names(viewModel)) == ["Good", "Middle"])
        viewModel.resetFilters()
        #expect(names(viewModel).count == 3)
    }

    @Test func averagesDropTheLeadingZero() {
        #expect(0.318.averageText == ".318")
        #expect(0.0.averageText == ".000")
        #expect(1.04.averageText == "1.040")
    }
    
    @Test(arguments: [(1, "only 1 at-bat"), (9, "only 9 at-bats"), (10, "in 10 at-bats")])
    func atBatsCaptionPointsOutSmallSamples(atBats: Int, caption: String) {
        let history = HistoricalMatchup(atBats: atBats, hits: 1, homeRuns: 0, battingAverage: 0.1, sluggingPercentage: 0.1)
        #expect(history.atBatsCaption == caption)
    }

    @Test func waitsForMatchupsOnlyUntilTheFirstLoad() {
        let viewModel = MatchupListViewModel(dataManager: DataManager(alwaysUseSampleData: true))
        #expect(viewModel.isWaitingForMatchups)
        viewModel.dataManager.loadIfNeeded()
        #expect(!viewModel.isWaitingForMatchups)
        viewModel.dataManager.matchups = []
        #expect(!viewModel.isWaitingForMatchups)
    }

    @Test func sortsBestForBatterFirst() {
        let viewModel = viewModel([
            Fixtures.matchup(name: "A", score: 90, historyAverage: 0.100, battingAverage: 0.200, recentAverage: 0.300, era: 5),
            Fixtures.matchup(name: "B", score: 80, historyAverage: 0.400, battingAverage: 0.300, recentAverage: 0.100, era: 4),
            Fixtures.matchup(name: "C", score: 70, historyAverage: 0.200, battingAverage: 0.250, recentAverage: 0.400, era: 3)
        ])
        #expect(names(viewModel) == ["A", "B", "C"])
        viewModel.sortBy = .battingAverage
        #expect(names(viewModel) == ["B", "C", "A"])
        viewModel.sortBy = .recentForm
        #expect(names(viewModel) == ["C", "A", "B"])
        viewModel.sortBy = .historicalAverage
        #expect(names(viewModel) == ["B", "C", "A"])
        viewModel.sortBy = .pitcherERA
        #expect(names(viewModel) == ["A", "B", "C"])
    }

    @Test func pitchersWithoutERASortLast() {
        let viewModel = viewModel([
            Fixtures.matchup(name: "Missing", era: nil),
            Fixtures.matchup(name: "Known", era: 0)
        ])
        viewModel.sortBy = .pitcherERA
        #expect(names(viewModel) == ["Known", "Missing"])
    }

    @Test func summaryUsesFilteredMatchups() {
        let viewModel = viewModel([
            Fixtures.matchup(name: "A", score: 80, favorability: .veryFavorable),
            Fixtures.matchup(name: "B", score: 60, favorability: .neutral),
            Fixtures.matchup(name: "Hidden", score: 0, historyAtBats: 0)
        ])
        #expect(viewModel.filteredMatchups.averageScore == 70)
        #expect(viewModel.filteredMatchups.favorableCount == 1)
    }
}
