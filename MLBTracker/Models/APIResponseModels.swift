// Models/APIResponseModels.swift - ENHANCED ERA DEBUGGING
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

// MARK: - Player Stats Response (FIXED)
struct PlayerStatsResponse: Codable {
    let people: [PlayerInfo]?
}

struct PlayerInfo: Codable {
    let id: Int
    let fullName: String
    let currentTeam: CurrentTeam?
    let primaryPosition: Position?
    let stats: [PlayerStatGroup]? // Add this line
}
struct CurrentTeam: Codable {
    let name: String
}

struct Position: Codable {
    let abbreviation: String
}

struct PlayerStatGroup: Codable {
    let splits: [PlayerStatSplit]
}

struct PlayerStatSplit: Codable {
    let stat: PlayerBattingStats
}

// FIXED: Handle both strings and numbers from API
struct PlayerBattingStats: Codable {
    let gamesPlayed: Int
    let atBats: Int
    let hits: Int
    let homeRuns: Int
    let rbi: Int
    let avg: Double
    
    // Custom decoder to handle string/number conversion
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        gamesPlayed = try container.decodeIfPresent(Int.self, forKey: .gamesPlayed) ?? 0
        atBats = try container.decodeIfPresent(Int.self, forKey: .atBats) ?? 0
        hits = try container.decodeIfPresent(Int.self, forKey: .hits) ?? 0
        homeRuns = try container.decodeIfPresent(Int.self, forKey: .homeRuns) ?? 0
        rbi = try container.decodeIfPresent(Int.self, forKey: .rbi) ?? 0
        
        // Handle avg as either string or double
        if let avgDouble = try? container.decode(Double.self, forKey: .avg) {
            avg = avgDouble
        } else if let avgString = try? container.decode(String.self, forKey: .avg) {
            avg = Double(avgString) ?? 0.0
        } else {
            avg = 0.0
        }
    }
    
    static let empty = PlayerBattingStats(gamesPlayed: 0, atBats: 0, hits: 0, homeRuns: 0, rbi: 0, avg: 0.0)
    
    private enum CodingKeys: String, CodingKey {
        case gamesPlayed, atBats, hits, homeRuns, rbi, avg
    }
    
    // Helper initializer for easy creation
    init(gamesPlayed: Int, atBats: Int, hits: Int, homeRuns: Int, rbi: Int, avg: Double) {
        self.gamesPlayed = gamesPlayed
        self.atBats = atBats
        self.hits = hits
        self.homeRuns = homeRuns
        self.rbi = rbi
        self.avg = avg
    }
    
    // Encoder for saving
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(gamesPlayed, forKey: .gamesPlayed)
        try container.encode(atBats, forKey: .atBats)
        try container.encode(hits, forKey: .hits)
        try container.encode(homeRuns, forKey: .homeRuns)
        try container.encode(rbi, forKey: .rbi)
        try container.encode(avg, forKey: .avg)
    }
}

// MARK: - Pitcher Stats Response (ENHANCED ERA DEBUGGING)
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
        
        // Parse innings pitched with debugging
        if let ipString = try? container.decode(String.self, forKey: .inningsPitched) {
            inningsPitched = Double(ipString) ?? 0.0
        } else if let ipDouble = try? container.decode(Double.self, forKey: .inningsPitched) {
            inningsPitched = ipDouble
            print("🔍 ERA DEBUG: IP from double: \(inningsPitched)")
        } else {
            inningsPitched = 0.0
            print("🔍 ERA DEBUG: No IP found, using 0.0")
        }
        
        // Parse WHIP with debugging
        if let whipString = try? container.decode(String.self, forKey: .whip) {
            whip = Double(whipString) ?? 0.0
        } else if let whipDouble = try? container.decode(Double.self, forKey: .whip) {
            whip = whipDouble
            print("🔍 ERA DEBUG: WHIP from double: \(whip)")
        } else {
            whip = 0.0
            print("🔍 ERA DEBUG: No WHIP found, using 0.0")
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

// MARK: - Batter vs Pitcher Response (FIXED)
struct BatterVsPitcherResponse: Codable {
    let stats: [VSStatGroup]?  // Made optional
}

struct VSStatGroup: Codable {
    let type: VSStatType?
    let group: VSStatGroupInfo?
    let totalSplits: Int?
    let exemptions: [String]?
    let splits: [VSStatSplit]
}

struct VSStatType: Codable {
    let displayName: String
}

struct VSStatGroupInfo: Codable {
    let displayName: String
}

struct VSStatSplit: Codable {
    let stat: BatterVsPitcherStats
    let batter: VSBatter?
    let pitcher: VSPitcher?
}

struct VSBatter: Codable {
    let id: Int
    let fullName: String
}

struct VSPitcher: Codable {
    let id: Int
    let fullName: String
}

struct BatterVsPitcherStats: Codable {
    let atBats: Int
    let hits: Int
    let homeRuns: Int
    let avg: Double
    let slg: Double
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        atBats = try container.decodeIfPresent(Int.self, forKey: .atBats) ?? 0
        hits = try container.decodeIfPresent(Int.self, forKey: .hits) ?? 0
        homeRuns = try container.decodeIfPresent(Int.self, forKey: .homeRuns) ?? 0
        
        // Handle avg and slg as either string or double
        if let avgDouble = try? container.decode(Double.self, forKey: .avg) {
            avg = avgDouble
        } else if let avgString = try? container.decode(String.self, forKey: .avg) {
            avg = Double(avgString) ?? 0.0
        } else {
            avg = 0.0
        }
        
        if let slgDouble = try? container.decode(Double.self, forKey: .slg) {
            slg = slgDouble
        } else if let slgString = try? container.decode(String.self, forKey: .slg) {
            slg = Double(slgString) ?? 0.0
        } else {
            slg = 0.0
        }
    }
    
    static let empty = BatterVsPitcherStats(atBats: 0, hits: 0, homeRuns: 0, avg: 0.0, slg: 0.0)
    
    private enum CodingKeys: String, CodingKey {
        case atBats, hits, homeRuns, avg, slg
    }
    
    // Helper initializer
    init(atBats: Int, hits: Int, homeRuns: Int, avg: Double, slg: Double) {
        self.atBats = atBats
        self.hits = hits
        self.homeRuns = homeRuns
        self.avg = avg
        self.slg = slg
    }
    
    // Encoder
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(atBats, forKey: .atBats)
        try container.encode(hits, forKey: .hits)
        try container.encode(homeRuns, forKey: .homeRuns)
        try container.encode(avg, forKey: .avg)
        try container.encode(slg, forKey: .slg)
    }
}

// MARK: - Game Log Response
struct GameLogResponse: Codable {
    let stats: [LogStatGroup]?  // Made optional
}

struct LogStatGroup: Codable {
    let splits: [LogStatSplit]
}

struct LogStatSplit: Codable {
    let stat: GameStats
}

struct GameStats: Codable {
    let atBats: Int
    let hits: Int
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        atBats = try container.decodeIfPresent(Int.self, forKey: .atBats) ?? 0
        hits = try container.decodeIfPresent(Int.self, forKey: .hits) ?? 0
    }
    
    private enum CodingKeys: String, CodingKey {
        case atBats, hits
    }
    
    // Helper initializer
    init(atBats: Int, hits: Int) {
        self.atBats = atBats
        self.hits = hits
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
    
    static let empty = TeamPitchingStats(era: 0, whip: 0, hits: 0, inningsPitched: 0, hitsPerNineInnings: 0)
    
    private enum CodingKeys: String, CodingKey {
        case era, whip, hits, inningsPitched, hitsPerNineInnings
    }
    
    // Helper initializer
    init(era: Double, whip: Double, hits: Double, inningsPitched: Double, hitsPerNineInnings: Double) {
        self.era = era
        self.whip = whip
        self.hits = hits
        self.inningsPitched = inningsPitched
        self.hitsPerNineInnings = hitsPerNineInnings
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

// MARK: - Teams Response
struct TeamsResponse: Codable {
    let teams: [TeamBasic]
}

struct TeamBasic: Codable {
    let id: Int
    let name: String
}

struct TeamBullpenRanking: Codable {
    let teamId: Int
    let teamName: String
    var rank: Int
    let stats: TeamPitchingStats
    
    static let empty = TeamBullpenRanking(teamId: 0, teamName: "Unknown", rank: 30, stats: TeamPitchingStats.empty)
}
