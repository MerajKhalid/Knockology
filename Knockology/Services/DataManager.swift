// Services/DataManager.swift
import Foundation
import Observation

/// Holds today's matchups and the state of loading them.
@Observable
@MainActor
final class DataManager {
    var matchups: [Matchup] = []
    private(set) var isLoading = false
    private(set) var error: Error?
    private(set) var lastUpdated: Date?
    private(set) var isShowingSampleData = false
    
    private let loader: MatchupLoader
    private let cacheManager: CacheManager
    private let alwaysUseSampleData: Bool
    @ObservationIgnored private var loadTask: Task<Void, Never>?
    @ObservationIgnored private var rankingsTask: Task<[TeamBullpenRanking], Never>?
    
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
        
        if wantsSampleData {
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
    
    /// Loads unless recent matchups are already shown or on their way. Call when a screen appears.
    func loadIfNeeded(now: Date = Date()) {
        if wantsSampleData == isShowingSampleData {
            if isLoading || isShowingSampleData { return }
            if error == nil, let lastUpdated, now.timeIntervalSince(lastUpdated) < AppConstants.matchupLifetime { return }
        }
        loadTodaysMatchups()
    }
    
    /// Loads again and returns when it's done, for pull to refresh.
    func refresh() async {
        loadTodaysMatchups()
        await loadTask?.value
    }
    
    private var wantsSampleData: Bool {
        alwaysUseSampleData || SampleData.isEnabled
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
