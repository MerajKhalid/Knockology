// ViewModels/MatchupListViewModel.swift
import Foundation
import Combine

class MatchupListViewModel: ObservableObject {
    @Published var matchups: [Matchup] = []
    @Published var filteredMatchups: [Matchup] = []
    @Published var isLoading = false
    @Published var error: Error?
    @Published var minAtBats: Int = AppConstants.minimumAtBatsDefault
    @Published var selectedFavorability: MatchupScore.Favorability?
    @Published var sortBy: SortOption = .score
    @Published var lastUpdated: Date?
    @Published private(set) var isShowingSampleData = false
    
    // Make dataManager accessible for testing
    let dataManager: DataManager
    private var cancellables = Set<AnyCancellable>()
    
    enum SortOption: String, CaseIterable {
        case score = "Score"
        case battingAverage = "Batting Average"
        case recentForm = "Recent Form"
        case pitcherERA = "Pitcher ERA"
        case historicalAverage = "Historical vs Pitcher"
        
        var keyPath: KeyPath<Matchup, Double> {
            switch self {
            case .score:
                return \.calculatedScore.overallScore
            case .battingAverage:
                return \.batter.battingAverage
            case .recentForm:
                return \.recentPerformance.average
            case .pitcherERA:
                return \.pitcher.era
            case .historicalAverage:
                return \.historicalStats.battingAverage
            }
        }
    }
    
    init(dataManager: DataManager = DataManager()) {
        self.dataManager = dataManager
        setupBindings()
    }
    
    private func setupBindings() {
        // Bind data manager properties
        dataManager.$matchups
            .assign(to: \.matchups, on: self)
            .store(in: &cancellables)
        
        dataManager.$isLoading
            .assign(to: \.isLoading, on: self)
            .store(in: &cancellables)
        
        dataManager.$error
            .assign(to: \.error, on: self)
            .store(in: &cancellables)
        
        dataManager.$lastUpdated
            .assign(to: \.lastUpdated, on: self)
            .store(in: &cancellables)
        
        dataManager.$isShowingSampleData
            .assign(to: \.isShowingSampleData, on: self)
            .store(in: &cancellables)
        
        // Auto-filter when properties change
        Publishers.CombineLatest4($matchups, $minAtBats, $selectedFavorability, $sortBy)
            .map { [weak self] matchups, minAB, favorability, sortBy in
                self?.applyFiltersAndSort(matchups: matchups, minAB: minAB, favorability: favorability, sortBy: sortBy) ?? []
            }
            .assign(to: \.filteredMatchups, on: self)
            .store(in: &cancellables)
    }
    
    func loadMatchups() {
        dataManager.loadTodaysMatchups()
    }
    
    func refreshMatchups() {
        dataManager.loadTodaysMatchups()
    }
    
    private func applyFiltersAndSort(matchups: [Matchup], minAB: Int, favorability: MatchupScore.Favorability?, sortBy: SortOption) -> [Matchup] {
        print("🔍 DEBUG: Applying filters - minAB: \(minAB), favorability: \(favorability?.rawValue ?? "None")")
        print("🔍 DEBUG: Input matchups: \(matchups.count)")
        
        let filtered = matchups.filter { matchup in
            let meetsMinAB = matchup.historicalStats.atBats >= minAB
            let meetsFavorability = favorability == nil || matchup.calculatedScore.favorability == favorability
            

            return meetsMinAB && meetsFavorability
        }
        
        print("🔍 DEBUG: After filtering: \(filtered.count) matchups")
        
        let sorted = filtered.sorted { lhs, rhs in
            switch sortBy {
            case .pitcherERA:
                return lhs.pitcher.era < rhs.pitcher.era // Lower ERA is better for batter
            default:
                return lhs[keyPath: sortBy.keyPath] > rhs[keyPath: sortBy.keyPath] // Higher is better
            }
        }
        
        print("🔍 DEBUG: After sorting: \(sorted.count) matchups")
        return sorted
    }
    
    var favorableMatchupsCount: Int {
        filteredMatchups.filter { $0.calculatedScore.favorability == .favorable || $0.calculatedScore.favorability == .veryFavorable }.count
    }
    
    var averageScore: Double {
        guard !filteredMatchups.isEmpty else { return 0 }
        return filteredMatchups.reduce(0) { $0 + $1.calculatedScore.overallScore } / Double(filteredMatchups.count)
    }
}
