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
    var selectedFavorability: MatchupScore.Favorability?
    var sortBy = SortOption.score
    
    enum SortOption: String, CaseIterable {
        case score = "Score"
        case battingAverage = "Batting Average"
        case recentForm = "Recent Form"
        case pitcherERA = "Pitcher ERA"
        case historicalAverage = "Historical vs Pitcher"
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
    
    /// Filters and sorts every time it is read, so read it once per view update.
    var filteredMatchups: [Matchup] {
        let filtered = matchups.filter { matchup in
            matchup.historicalStats.atBats >= minAtBats
                && (selectedFavorability == nil || matchup.calculatedScore.favorability == selectedFavorability)
        }
        
        return switch sortBy {
        case .score:
            filtered.sorted { $0.calculatedScore.overallScore > $1.calculatedScore.overallScore }
        case .battingAverage:
            filtered.sorted { $0.batter.battingAverage > $1.batter.battingAverage }
        case .recentForm:
            filtered.sorted { $0.recentPerformance.average > $1.recentPerformance.average }
        case .pitcherERA:
            // A lower ERA means a better pitcher. Pitchers without one go last.
            filtered.sorted { ($0.pitcher.era ?? .infinity) < ($1.pitcher.era ?? .infinity) }
        case .historicalAverage:
            filtered.sorted { $0.historicalStats.battingAverage > $1.historicalStats.battingAverage }
        }
    }
    
    func resetFilters() {
        chosenMinAtBats = nil
        selectedFavorability = nil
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
