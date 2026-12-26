// Utilities/CacheManager.swift
import Foundation

/// Matchups saved from an earlier download.
struct SavedMatchups: Codable, Sendable {
    let day: Date
    let savedAt: Date
    let matchups: [Matchup]
}

/// Saves downloaded data as files, so the next launch has something to show right away.
struct CacheManager: Sendable {
    private let directory: URL
    
    private var matchupsFile: URL { directory.appending(path: "matchups.json") }
    private var rankingsFile: URL { directory.appending(path: "relief-rankings.json") }
    
    init(directory: URL = .cachesDirectory.appending(path: "Knockology")) {
        self.directory = directory
    }
    
    var hasMatchups: Bool {
        FileManager.default.fileExists(atPath: matchupsFile.path())
    }
    
    /// Runs in the background, since a full day is about half a megabyte.
    @concurrent
    func saveMatchups(_ matchups: [Matchup], for day: Date, at savedAt: Date) async throws {
        try write(SavedMatchups(day: day, savedAt: savedAt, matchups: matchups), to: matchupsFile)
    }
    
    /// Returns nil when nothing readable is saved for that day.
    @concurrent
    func savedMatchups(for day: Date) async -> SavedMatchups? {
        guard let saved = read(SavedMatchups.self, from: matchupsFile),
              Calendar.current.isDate(saved.day, inSameDayAs: day) else {
            return nil
        }
        return saved
    }
    
    func saveBullpenRankings(_ rankings: [TeamBullpenRanking]) {
        try? write(rankings, to: rankingsFile)
    }
    
    func bullpenRankings() -> [TeamBullpenRanking]? {
        read([TeamBullpenRanking].self, from: rankingsFile)
    }
    
    func clear() {
        try? FileManager.default.removeItem(at: matchupsFile)
        try? FileManager.default.removeItem(at: rankingsFile)
    }
    
    /// Removes downloads that earlier versions kept in UserDefaults.
    static func removeOldCache(from userDefaults: UserDefaults = .standard) {
        for key in ["cached_matchups", "cached_relief_rankings", "cached_bullpen_rankings", "cache_timestamp"] {
            userDefaults.removeObject(forKey: key)
        }
    }
    
    private func write(_ value: some Encodable, to file: URL) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try JSONEncoder().encode(value).write(to: file, options: .atomic)
    }
    
    private func read<Value: Decodable>(_ type: Value.Type, from file: URL) -> Value? {
        guard let data = try? Data(contentsOf: file) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}
