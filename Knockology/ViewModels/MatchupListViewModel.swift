// ViewModels/MatchupListViewModel.swift
import Foundation
import Observation

/// Filters and sorts the shared matchups. Each screen has its own, so filters on one don't affect another.
@Observable
@MainActor
final class MatchupListViewModel {
    let dataManager: DataManager
    private let settings: AppSettings
    /// Nil until the user picks a minimum in Filters.
    private var chosenMinAtBats: Int?
    private(set) var levels = Set(MatchupScore.Favorability.allCases)
    var sortBy = SortOption.score
    
    enum SortOption: String, CaseIterable {
        case score = "Score"
        case battingAverage = "Batting average"
        case recentForm = "Recent form"
        case pitcherERA = "Pitcher ERA"
        case historicalAverage = "History vs pitcher"
    }
    
    init(dataManager: DataManager, settings: AppSettings = AppSettings()) {
        self.dataManager = dataManager
        self.settings = settings
    }
    
    var minAtBats: Int {
        get { chosenMinAtBats ?? settings.defaultMinAtBats }
        set { chosenMinAtBats = newValue }
    }
    
    var matchups: [Matchup] { dataManager.matchups }
    var isLoading: Bool { dataManager.isLoading }
    var error: Error? { dataManager.error }
    var lastUpdated: Date? { dataManager.lastUpdated }
    var isShowingSampleData: Bool { dataManager.isShowingSampleData }
    /// The day the matchups on screen belong to, or the day about to load.
    var day: Date { dataManager.shownDay ?? GameDay.current }
    /// True until the first load finishes or fails.
    var isWaitingForMatchups: Bool {
        matchups.isEmpty && (isLoading || (lastUpdated == nil && error == nil))
    }
    
    /// Filters and sorts every time it is read, so read it once per view update.
    var filteredMatchups: [Matchup] {
        let filtered = matchups.filter { matchup in
            matchup.historicalStats.atBats >= minAtBats
                && levels.contains(matchup.calculatedScore.favorability)
        }
        
        return switch sortBy {
        case .score:
            filtered.sorted { $0.calculatedScore.overallScore > $1.calculatedScore.overallScore }
        case .battingAverage:
            filtered.sorted { $0.batter.battingAverage > $1.batter.battingAverage }
        case .recentForm:
            filtered.sorted { $0.recentPerformance.average > $1.recentPerformance.average }
        case .pitcherERA:
            // A higher ERA is better for the batter. Pitchers without one go last.
            filtered.sorted { ($0.pitcher.era ?? -1) > ($1.pitcher.era ?? -1) }
        case .historicalAverage:
            filtered.sorted { $0.historicalStats.battingAverage > $1.historicalStats.battingAverage }
        }
    }
    
    /// Shows or hides one matchup level.
    func toggle(_ level: MatchupScore.Favorability) {
        levels.formSymmetricDifference([level])
    }
    
    func resetFilters() {
        chosenMinAtBats = nil
        levels = Set(MatchupScore.Favorability.allCases)
        sortBy = .score
    }
}

extension [Matchup] {
    var favorableCount: Int {
        count { [.favorable, .veryFavorable].contains($0.calculatedScore.favorability) }
    }
    
    var averageScore: Double {
        isEmpty ? 0 : reduce(0) { $0 + $1.calculatedScore.overallScore } / Double(count)
    }
}
