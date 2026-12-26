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

    @Test func filtersByFavorability() {
        let viewModel = viewModel([
            Fixtures.matchup(name: "Good", favorability: .favorable),
            Fixtures.matchup(name: "Bad", favorability: .unfavorable)
        ])
        viewModel.selectedFavorability = .favorable
        #expect(names(viewModel) == ["Good"])
        viewModel.selectedFavorability = nil
        #expect(names(viewModel).count == 2)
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
        #expect(names(viewModel) == ["C", "B", "A"])
    }

    @Test func pitchersWithoutERASortLast() {
        let viewModel = viewModel([
            Fixtures.matchup(name: "Missing", era: nil),
            Fixtures.matchup(name: "Known", era: 6)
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
