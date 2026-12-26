// Models/Pitcher.swift
import Foundation

struct Pitcher: Codable, Hashable, Identifiable {
    let id: Int
    let name: String
    let team: String
    /// ERA and WHIP are nil when the pitcher has not pitched this season.
    let era: Double?
    let wins: Int
    let losses: Int
    let strikeouts: Int
    let walks: Int
    let innings: Double
    let whip: Double?
    
    enum CodingKeys: String, CodingKey {
        case id, name, team, era, wins, losses
        case strikeouts = "so"
        case walks = "bb"
        case innings = "ip"
        case whip
    }
}
