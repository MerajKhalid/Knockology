// Services/DataManager.swift
import Foundation
import Combine

/// Holds today's matchups and the state of loading them.
@MainActor
class DataManager: ObservableObject {
    @Published var matchups: [Matchup] = []
    @Published private(set) var isLoading = false
    @Published private(set) var error: Error?
    @Published private(set) var lastUpdated: Date?
    @Published private(set) var isShowingSampleData = false
    
    private let loader: MatchupLoader
    private let cacheManager: CacheManager
    private let alwaysUseSampleData: Bool
    private var loadTask: Task<Void, Never>?
    private var rankingsTask: Task<[TeamBullpenRanking], Never>?
    
    /// Pass `alwaysUseSampleData: true` in previews and tests to avoid all network requests.
    init(
        alwaysUseSampleData: Bool = false,
        api: MLBStatsAPI = .shared,
        cacheManager: CacheManager = CacheManager()
    ) {
        self.alwaysUseSampleData = alwaysUseSampleData
        self.loader = MatchupLoader(api: api)
        self.cacheManager = cacheManager
        if !alwaysUseSampleData {
            rankingsTask = Task { await Self.loadBullpenRankings(api: api, cacheManager: cacheManager) }
        }
    }
    
    func loadTodaysMatchups() {
        // Stop any earlier load so it can't replace what is loaded now.
        loadTask?.cancel()
        
        if alwaysUseSampleData || SampleData.isEnabled {
            showSampleData()
            return
        }
        
        if isShowingSampleData {
            matchups = []
            lastUpdated = nil
            isShowingSampleData = false
        }
        
        isLoading = true
        error = nil
        cacheManager.clearCache()
        
        loadTask = Task {
            do {
                let data = try await loader.loadMatchupData()
                let builder = MatchupBuilder(bullpenRankings: await rankingsTask?.value ?? [])
                guard !Task.isCancelled else { return }
                matchups = data.compactMap(builder.matchup)
                lastUpdated = Date()
            } catch {
                guard !Task.isCancelled else { return }
                self.error = error
            }
            isLoading = false
        }
    }
    
    private func showSampleData() {
        matchups = SampleData.matchups
        lastUpdated = Date()
        error = nil
        isLoading = false
        isShowingSampleData = true
    }
    
    /// Falls back to the last saved rankings when the request fails.
    private static func loadBullpenRankings(api: MLBStatsAPI, cacheManager: CacheManager) async -> [TeamBullpenRanking] {
        let cached = cacheManager.getCachedBullpenRankings() ?? []
        guard let rankings = try? await api.fetchAllTeamBullpenRankings() else { return cached }
        cacheManager.cacheBullpenRankings(rankings)
        return rankings
    }
}
