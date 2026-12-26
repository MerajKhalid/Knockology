// Utilities/CacheManager.swift
import Foundation

class CacheManager {
    private let userDefaults: UserDefaults
    private let matchupsKey = "cached_matchups"
    private let bullpenRankingsKey = "cached_relief_rankings"
    /// Whole-team rankings saved by earlier versions; only ever removed.
    private let oldRankingsKey = "cached_bullpen_rankings"
    private let cacheTimestampKey = "cache_timestamp"
    private let cacheExpirationInterval: TimeInterval = 300 // 5 minutes
    
    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }
    
    func cacheMatchups(_ matchups: [Matchup]) {
        if let data = try? JSONEncoder().encode(matchups) {
            userDefaults.set(data, forKey: matchupsKey)
            userDefaults.set(Date(), forKey: cacheTimestampKey)
        }
    }
    
    func getCachedMatchups() -> [Matchup]? {
        guard let data = userDefaults.data(forKey: matchupsKey),
              let matchups = try? JSONDecoder().decode([Matchup].self, from: data),
              let timestamp = userDefaults.object(forKey: cacheTimestampKey) as? Date,
              Date().timeIntervalSince(timestamp) < cacheExpirationInterval else {
            return nil
        }
        return matchups
    }
    
    func cacheBullpenRankings(_ rankings: [TeamBullpenRanking]) {
        if let data = try? JSONEncoder().encode(rankings) {
            userDefaults.set(data, forKey: bullpenRankingsKey)
        }
    }
    
    func getCachedBullpenRankings() -> [TeamBullpenRanking]? {
        guard let data = userDefaults.data(forKey: bullpenRankingsKey),
              let rankings = try? JSONDecoder().decode([TeamBullpenRanking].self, from: data) else {
            return nil
        }
        return rankings
    }
    
    func clearCache() {
        userDefaults.removeObject(forKey: matchupsKey)
        userDefaults.removeObject(forKey: bullpenRankingsKey)
        userDefaults.removeObject(forKey: oldRankingsKey)
        userDefaults.removeObject(forKey: cacheTimestampKey)
    }
}
