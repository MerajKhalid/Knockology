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
    
    private(set) var hasCachedMatchups: Bool
    
    private let api: MLBStatsAPI
    private let cacheManager: CacheManager
    private let alwaysUseSampleData: Bool
    private let today: () -> Date
    /// The game day the matchups on screen belong to.
    @ObservationIgnored private var shownDay: Date?
    @ObservationIgnored private var loadTask: Task<Void, Never>?
    
    /// Pass `alwaysUseSampleData: true` in previews and tests to avoid all network requests.
    init(
        alwaysUseSampleData: Bool = false,
        api: MLBStatsAPI = .shared,
        cacheManager: CacheManager = CacheManager(),
        today: @escaping () -> Date = { GameDay.current }
    ) {
        self.alwaysUseSampleData = alwaysUseSampleData
        self.api = api
        self.cacheManager = cacheManager
        self.today = today
        hasCachedMatchups = cacheManager.hasMatchups
    }
    
    /// Downloads matchups. Whatever is shown or saved for today stays on screen until they arrive.
    func loadTodaysMatchups() {
        startLoading(acceptingRecentCache: false)
    }
    
    /// Loads unless recent matchups are already shown or on their way. Call when a screen appears.
    func loadIfNeeded(now: Date = Date()) {
        if wantsSampleData == isShowingSampleData {
            if isLoading || isShowingSampleData { return }
            if error == nil, isShowing(today()), let lastUpdated, isRecent(lastUpdated, now: now) { return }
        }
        startLoading(acceptingRecentCache: true)
    }
    
    /// Loads again and returns when it's done, for pull to refresh.
    func refresh() async {
        loadTodaysMatchups()
        await loadTask?.value
    }
    
    /// Deletes saved downloads. Matchups on screen stay until the next load.
    func clearCache() {
        cacheManager.clear()
        hasCachedMatchups = cacheManager.hasMatchups
    }
    
    private func startLoading(acceptingRecentCache: Bool) {
        // Stop any earlier load so it can't replace what is loaded now.
        loadTask?.cancel()
        
        if wantsSampleData {
            showSampleData()
            return
        }
        
        let day = today()
        if isShowingSampleData || !isShowing(day) {
            matchups = []
            lastUpdated = nil
            shownDay = nil
            isShowingSampleData = false
        }
        
        isLoading = true
        error = nil
        
        loadTask = Task {
            if shownDay == nil, let saved = await cacheManager.savedMatchups(for: day), !Task.isCancelled {
                show(saved.matchups, for: day, updatedAt: saved.savedAt)
                if acceptingRecentCache, isRecent(saved.savedAt, now: Date()) {
                    isLoading = false
                    return
                }
            }
            guard !Task.isCancelled else { return }
            await download(day)
        }
    }
    
    private func download(_ day: Date) async {
        do {
            async let rankings = Self.loadBullpenRankings(api: api, cacheManager: cacheManager)
            let data = try await MatchupLoader(api: api).loadMatchupData(on: day)
            let builder = MatchupBuilder(bullpenRankings: await rankings)
            guard !Task.isCancelled else { return }
            
            let now = Date()
            show(data.map(builder.matchup), for: day, updatedAt: now)
            // Without a saved copy the next launch just downloads again, so a failure here isn't reported.
            try? await cacheManager.saveMatchups(matchups, for: day, at: now)
            hasCachedMatchups = cacheManager.hasMatchups
        } catch {
            guard !Task.isCancelled else { return }
            self.error = error
        }
        guard !Task.isCancelled else { return }
        isLoading = false
    }
    
    private func show(_ matchups: [Matchup], for day: Date, updatedAt: Date) {
        self.matchups = matchups
        shownDay = day
        lastUpdated = updatedAt
    }
    
    private func isShowing(_ day: Date) -> Bool {
        shownDay.map { Calendar.current.isDate($0, inSameDayAs: day) } ?? false
    }
    
    private func isRecent(_ date: Date, now: Date) -> Bool {
        now.timeIntervalSince(date) < AppConstants.matchupLifetime
    }
    
    private var wantsSampleData: Bool {
        alwaysUseSampleData || SampleData.isEnabled
    }
    
    private func showSampleData() {
        matchups = SampleData.matchups
        shownDay = nil
        lastUpdated = Date()
        error = nil
        isLoading = false
        isShowingSampleData = true
    }
    
    /// Falls back to the last saved rankings when the request fails.
    private static func loadBullpenRankings(api: MLBStatsAPI, cacheManager: CacheManager) async -> [TeamBullpenRanking] {
        guard let rankings = try? await api.fetchAllTeamBullpenRankings() else {
            return cacheManager.bullpenRankings() ?? []
        }
        cacheManager.saveBullpenRankings(rankings)
        return rankings
    }
}
