// Models/BullpenStats.swift
import Foundation

struct BullpenStats: Codable, Hashable {
    let teamName: String
    let hitsAllowed: Int
    let inningsPitched: Double
    let era: Double
    let whip: Double  // Change back from hitsPerInning
    let rank: Int
    let hitsPerNineInnings: Double
    
    enum CodingKeys: String, CodingKey {
        case teamName = "team"
        case hitsAllowed = "hits"
        case inningsPitched = "ip"
        case era, whip, rank
        case hitsPerNineInnings = "h9"
    }
}
