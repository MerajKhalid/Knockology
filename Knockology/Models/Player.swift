// Models/Player.swift
import Foundation

struct Player: Codable, Hashable, Identifiable {
    let id: Int
    let name: String
    let team: String
    let position: String
    let battingAverage: Double
    let homeRuns: Int
    let rbi: Int
    let hits: Int
    let atBats: Int
    let games: Int
    
    enum CodingKeys: String, CodingKey {
        case id, name, team, position
        case battingAverage = "avg"
        case homeRuns = "hr"
        case rbi, hits
        case atBats = "ab"
        case games = "g"
    }
}

struct RecentPerformance: Codable, Hashable {
    let games: Int
    let hits: Int
    let atBats: Int
    let average: Double
    let gameLog: [GamePerformance]?  // New: individual game data
}

struct GamePerformance: Codable, Hashable {
    let atBats: Int
    let hits: Int
}
