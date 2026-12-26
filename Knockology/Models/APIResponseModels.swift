// Models/APIResponseModels.swift
import Foundation

// MARK: - Schedule Response Models
struct MLBScheduleResponse: Codable {
    let dates: [DateInfo]
}

struct DateInfo: Codable {
    let games: [Game]
}

struct Game: Codable {
    let gamePk: Int
    let teams: Teams
    let status: Status
}

struct Teams: Codable {
    let away: Team
    let home: Team
}

struct Team: Codable {
    let team: BasicTeam
    let probablePitcher: ProbablePitcher?
}

struct BasicTeam: Codable {
    let id: Int
    let name: String
}

struct ProbablePitcher: Codable {
    let id: Int
    let fullName: String
}

struct Status: Codable {
    let statusCode: String
    let detailedState: String
}

// MARK: - Batter Stats Response
struct BattersResponse: Decodable {
    let people: [BatterInfo]?
}

struct BatterInfo: Decodable {
    let id: Int
    let fullName: String
    let stats: [BattingStatGroup]?
    
    /// The splits of one kind of stats, or none when the API sent nothing for it.
    func splits(_ type: BattingStatType) -> [BattingStatSplit] {
        (stats ?? []).filter { $0.type?.displayName == type.rawValue }.flatMap(\.splits)
    }
}

/// The kinds of stats requested for a batter, by their API names.
enum BattingStatType: String {
    case season
    case gameLog
    /// One split per season against the pitcher.
    case versusPitcher = "vsPlayer"
    case careerVersusPitcher = "vsPlayerTotal"
}

struct BattingStatGroup: Decodable {
    let type: BattingStatTypeInfo?
    let splits: [BattingStatSplit]
}

struct BattingStatTypeInfo: Decodable {
    let displayName: String
}

struct BattingStatSplit: Decodable {
    let stat: BattingStats
    /// Only sent for stats against a pitcher.
    let batter: BattingStatPerson?
    let pitcher: BattingStatPerson?
}

struct BattingStatPerson: Decodable {
    let id: Int
}

/// Missing counts and rates become zero. The API sends rates as text, such as ".287".
struct BattingStats: Decodable {
    let gamesPlayed: Int
    let atBats: Int
    let hits: Int
    let homeRuns: Int
    let rbi: Int
    let avg: Double
    let slg: Double
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        func count(_ key: CodingKeys) throws -> Int {
            try container.decodeIfPresent(Int.self, forKey: key) ?? 0
        }
        func rate(_ key: CodingKeys) -> Double {
            if let number = try? container.decode(Double.self, forKey: key) { return number }
            return (try? container.decode(String.self, forKey: key)).flatMap(Double.init) ?? 0
        }
        
        gamesPlayed = try count(.gamesPlayed)
        atBats = try count(.atBats)
        hits = try count(.hits)
        homeRuns = try count(.homeRuns)
        rbi = try count(.rbi)
        avg = rate(.avg)
        slg = rate(.slg)
    }
    
    private enum CodingKeys: String, CodingKey {
        case gamesPlayed, atBats, hits, homeRuns, rbi, avg, slg
    }
}

// MARK: - Pitcher Stats Response
struct PitcherStatsResponse: Codable {
    let people: [PitcherInfo]?
}



struct PitcherInfo: Codable {
    let id: Int
    let fullName: String
    let currentTeam: PitcherCurrentTeam?
    let stats: [PitcherStatGroup]?
}

struct PitcherCurrentTeam: Codable {
    let name: String
}

struct PitcherStatGroup: Codable {
    let splits: [PitcherStatSplit]
    
    // Add this regular initializer (keep everything else)
    init(splits: [PitcherStatSplit]) {
        self.splits = splits
    }
    
    // Add custom init for debugging
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        splits = try container.decode([PitcherStatSplit].self, forKey: .splits)
    }
    
    private enum CodingKeys: String, CodingKey {
        case splits
    }
}

struct PitcherStatSplit: Codable {
    let stat: PitcherStats
}

// ENHANCED: Maximum ERA debugging
struct PitcherStats: Codable {
    let era: Double
    let wins: Int
    let losses: Int
    let strikeOuts: Int
    let baseOnBalls: Int
    let inningsPitched: Double
    let whip: Double
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        
        // Parse integers normally
        // Parse integers normally
        wins = try container.decodeIfPresent(Int.self, forKey: .wins) ?? 0
        losses = try container.decodeIfPresent(Int.self, forKey: .losses) ?? 0
        strikeOuts = try container.decodeIfPresent(Int.self, forKey: .strikeOuts) ?? 0
        baseOnBalls = try container.decodeIfPresent(Int.self, forKey: .baseOnBalls) ?? 0

        // Parse ERA (keep the working logic, remove debug prints)
        if container.contains(.era) {
            do {
                let rawStringValue = try container.decode(String.self, forKey: .era)
                if let parsedDouble = Double(rawStringValue) {
                    era = parsedDouble
                } else {
                    let trimmed = rawStringValue.trimmingCharacters(in: .whitespacesAndNewlines)
                    era = Double(trimmed) ?? 0.0
                }
            } catch {
                do {
                    era = try container.decode(Double.self, forKey: .era)
                } catch {
                    era = 0.0
                }
            }
        } else {
            era = 0.0
        }
        
        // Parse innings pitched
        if let ipString = try? container.decode(String.self, forKey: .inningsPitched) {
            inningsPitched = Double(ipString) ?? 0.0
        } else if let ipDouble = try? container.decode(Double.self, forKey: .inningsPitched) {
            inningsPitched = ipDouble
        } else {
            inningsPitched = 0.0
        }
        
        // Parse WHIP
        if let whipString = try? container.decode(String.self, forKey: .whip) {
            whip = Double(whipString) ?? 0.0
        } else if let whipDouble = try? container.decode(Double.self, forKey: .whip) {
            whip = whipDouble
        } else {
            whip = 0.0
        }
        
    }
    
    static let empty = PitcherStats(era: 0, wins: 0, losses: 0, strikeOuts: 0, baseOnBalls: 0, inningsPitched: 0, whip: 0)
    
    private enum CodingKeys: String, CodingKey {
        case era, wins, losses, strikeOuts, baseOnBalls, inningsPitched, whip
    }
    
    // Helper initializer
    init(era: Double, wins: Int, losses: Int, strikeOuts: Int, baseOnBalls: Int, inningsPitched: Double, whip: Double) {
        self.era = era
        self.wins = wins
        self.losses = losses
        self.strikeOuts = strikeOuts
        self.baseOnBalls = baseOnBalls
        self.inningsPitched = inningsPitched
        self.whip = whip
    }
    
    // Encoder
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(era, forKey: .era)
        try container.encode(wins, forKey: .wins)
        try container.encode(losses, forKey: .losses)
        try container.encode(strikeOuts, forKey: .strikeOuts)
        try container.encode(baseOnBalls, forKey: .baseOnBalls)
        try container.encode(inningsPitched, forKey: .inningsPitched)
        try container.encode(whip, forKey: .whip)
    }
}

// MARK: - Team Stats Response (FIXED)
struct TeamStatsResponse: Codable {
    let stats: [TeamStatGroup]?  // Made optional
}

struct TeamStatGroup: Codable {
    let splits: [TeamStatSplit]
}

struct TeamStatSplit: Codable {
    let team: BasicTeam
    let stat: TeamPitchingStats
}

struct TeamPitchingStats: Codable {
    let era: Double
    let whip: Double
    let hits: Double
    let inningsPitched: Double
    let hitsPerNineInnings: Double
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        // Handle all doubles that might come as strings
        if let eraDouble = try? container.decode(Double.self, forKey: .era) {
            era = eraDouble
        } else if let eraString = try? container.decode(String.self, forKey: .era) {
            era = Double(eraString) ?? 0.0
        } else {
            era = 0.0
        }
        
        if let whipDouble = try? container.decode(Double.self, forKey: .whip) {
            whip = whipDouble
        } else if let whipString = try? container.decode(String.self, forKey: .whip) {
            whip = Double(whipString) ?? 0.0
        } else {
            whip = 0.0
        }
        
        if let hitsDouble = try? container.decode(Double.self, forKey: .hits) {
            hits = hitsDouble
        } else if let hitsString = try? container.decode(String.self, forKey: .hits) {
            hits = Double(hitsString) ?? 0.0
        } else {
            hits = 0.0
        }
        
        if let ipDouble = try? container.decode(Double.self, forKey: .inningsPitched) {
            inningsPitched = ipDouble
        } else if let ipString = try? container.decode(String.self, forKey: .inningsPitched) {
            inningsPitched = Double(ipString) ?? 0.0
        } else {
            inningsPitched = 0.0
        }
        
        if let h9Double = try? container.decode(Double.self, forKey: .hitsPerNineInnings) {
            hitsPerNineInnings = h9Double
        } else if let h9String = try? container.decode(String.self, forKey: .hitsPerNineInnings) {
            hitsPerNineInnings = Double(h9String) ?? 0.0
        } else {
            hitsPerNineInnings = 0.0
        }
    }
    
    private enum CodingKeys: String, CodingKey {
        case era, whip, hits, inningsPitched
        case hitsPerNineInnings = "hitsPer9Inn"
    }
}

// MARK: - Roster Response
struct RosterResponse: Codable {
    let roster: [RosterPlayer]
}

struct RosterPlayer: Codable {
    let person: RosterPerson
    let position: RosterPosition
}

struct RosterPerson: Codable {
    let id: Int
    let fullName: String
}

struct RosterPosition: Codable {
    let type: String
}

// MARK: - Bullpen Rankings
struct TeamBullpenRanking: Codable {
    let teamId: Int
    let teamName: String
    let rank: Int
    let stats: TeamPitchingStats
}
