// Services/MLBStatsAPI.swift - REMOVED ERA FALLBACKS, ENHANCED DEBUGGING
import Foundation
import Combine

class MLBStatsAPI {
    static let shared = MLBStatsAPI()
    private let session = URLSession.shared
    let baseURL = "https://statsapi.mlb.com/api/v1"
    
    private init() {}
    
    // MARK: - Main API Calls (NO ERA FALLBACKS)
    
    func fetchTodaysGames() -> AnyPublisher<MLBScheduleResponse, Error> {
        let today = Date()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MM/dd/yyyy"
        let dateString = dateFormatter.string(from: today)
        //let dateString = "06/20/2025"  // Change this to whatever date you want
        print("🔍 DATE DEBUG: Using date string: \(dateString)")
        print("🔍 DATE DEBUG: Full URL will be: \(baseURL)/schedule?sportId=1&date=\(dateString)&hydrate=probablePitcher")

        
        print("🔍 DEBUG: API - Fetching games for date: \(dateString)")
        
        let url = URL(string: "\(baseURL)/schedule?sportId=1&date=\(dateString)&hydrate=probablePitcher")!
        print("🔍 DEBUG: API - Schedule URL: \(url)")
        
        return performRequest(url: url, responseType: MLBScheduleResponse.self)
            .handleEvents(
                receiveOutput: { response in
                    print("🔍 DEBUG: API - Schedule response: \(response.dates.count) dates")
                    if let games = response.dates.first?.games {
                        print("🔍 DEBUG: API - Games found: \(games.count)")
                    }
                }
            )
            .eraseToAnyPublisher()
    }
    
    func fetchPlayerBattingStats(playerId: Int, season: Int = Calendar.current.component(.year, from: Date())) -> AnyPublisher<PlayerStatsResponse, Error> {
        let url = URL(string: "\(baseURL)/people/\(playerId)?hydrate=stats(group=[hitting],type=[season],season=\(season))")!
        
        return performRequest(url: url, responseType: PlayerStatsResponse.self)
            .handleEvents(
                receiveOutput: { response in
                    print("🔍 DEBUG: API - Player \(playerId) stats: \(response.people?.first?.fullName ?? "Unknown")")
                }
            )
            .eraseToAnyPublisher()
    }
    
    // CHANGED: NO SEASON FALLBACKS FOR PITCHER STATS - WE WANT REAL ERA OR NOTHING
    func fetchPitcherStats(pitcherId: Int, season: Int = Calendar.current.component(.year, from: Date())) -> AnyPublisher<PitcherStatsResponse, Error> {
        let url = URL(string: "\(baseURL)/people/\(pitcherId)?hydrate=stats(group=[pitching],type=[season],season=\(season))")!
    
        
        return performRequest(url: url, responseType: PitcherStatsResponse.self)
            .handleEvents(
                receiveOutput: { response in

                    if let stats = response.people?.first?.stats?.first?.splits.first?.stat {

                    } else {
                        
                    }
                }
            )
            .eraseToAnyPublisher()
    }
    
    // KEEP FALLBACKS FOR HISTORICAL DATA (this is fine)
    func fetchBatterVsPitcherStats(batterId: Int, pitcherId: Int) -> AnyPublisher<BatterVsPitcherResponse, Error> {
        let url = URL(string: "\(baseURL)/people/\(batterId)/stats?stats=vsPlayer&opposingPlayerId=\(pitcherId)&group=hitting")!
        print("🔍 DEBUG: API - Batter vs Pitcher URL: \(url)")
        
        return performRequest(url: url, responseType: BatterVsPitcherResponse.self)
            .handleEvents(
                receiveOutput: { response in
                    let stats = response.stats?.first?.splits.first?.stat
                    print("🔍 DEBUG: API  - B vs P \(batterId) vs \(pitcherId): \(stats?.atBats ?? 0) AB")

                }
            )
            .eraseToAnyPublisher()
    }
    
    func fetchTeamBullpenStats(teamId: Int, season: Int = Calendar.current.component(.year, from: Date())) -> AnyPublisher<TeamStatsResponse, Error> {
        let url = URL(string: "\(baseURL)/teams/\(teamId)/stats?stats=season&season=\(season)&group=pitching")!
        
        return performRequest(url: url, responseType: TeamStatsResponse.self)
    }
    
    // KEEP FALLBACKS FOR RECENT PERFORMANCE (this is fine)
    func fetchPlayerGameLog(playerId: Int, limit: Int = 10) -> AnyPublisher<GameLogResponse, Error> {
        let url = URL(string: "\(baseURL)/people/\(playerId)/stats?stats=gameLog&limit=\(limit)&group=hitting")!
        
        return performRequest(url: url, responseType: GameLogResponse.self)
            .handleEvents(
                receiveOutput: { response in
                    let gameCount = response.stats?.first?.splits.count ?? 0
                    print("🔍 DEBUG: API - Game log for \(playerId): \(gameCount) games")
                }
            )
            .eraseToAnyPublisher()
    }
    
    func fetchTeamRoster(teamId: Int) -> AnyPublisher<RosterResponse, Error> {
        let url = URL(string: "\(baseURL)/teams/\(teamId)/roster")!
        
        return performRequest(url: url, responseType: RosterResponse.self)
            .handleEvents(
                receiveOutput: { response in
                    print("🔍 DEBUG: API - Roster for team \(teamId): \(response.roster.count) players")
                }
            )
            .eraseToAnyPublisher()
    }
    
    func fetchAllTeamBullpenRankings() -> AnyPublisher<[TeamBullpenRanking], Error> {
        let url = URL(string: "\(baseURL)/teams?sportId=1")!
        
        return performRequest(url: url, responseType: TeamsResponse.self)
            .flatMap { response in
                let teamPublishers = response.teams.map { team in
                    self.fetchTeamBullpenStats(teamId: team.id)
                        .map { statsResponse in
                            let stats: TeamPitchingStats
                            if let teamStats = statsResponse.stats?.first?.splits.first?.stat {
                                stats = teamStats
                            } else {
                                stats = TeamPitchingStats.empty
                            }
                            
                            return TeamBullpenRanking(
                                teamId: team.id,
                                teamName: team.name,
                                rank: 0,
                                stats: stats
                            )
                        }
                        .catch { _ in
                            Just(TeamBullpenRanking.empty).setFailureType(to: Error.self)
                        }
                }
                
                return Publishers.MergeMany(teamPublishers)
                    .collect()
                    .map { rankings in
                        rankings.sorted { $0.stats.era < $1.stats.era }
                            .enumerated()
                            .map { index, ranking in
                                var rankedStats = ranking
                                rankedStats.rank = index + 1
                                return rankedStats
                            }
                    }
            }
            .eraseToAnyPublisher()
    }
    
    // MARK: - Helper Methods
    
    func performRequest<T: Codable>(url: URL, responseType: T.Type) -> AnyPublisher<T, Error> {
        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("BattingMatchupApp/1.0", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 30.0
        
        print("🔍 DEBUG: API - Making request to: \(url)")
        
        return session.dataTaskPublisher(for: request)
            .handleEvents(
                receiveOutput: { data, response in
                    print("🔍 DEBUG: API - Response size: \(data.count) bytes")
                    if let httpResponse = response as? HTTPURLResponse {
                        print("🔍 DEBUG: API - HTTP Status: \(httpResponse.statusCode)")
                    }
                }
            )
            .map(\.data)
            .decode(type: T.self, decoder: JSONDecoder())
            .catch { error -> AnyPublisher<T, Error> in
                print("🔍 DEBUG: API - Error for \(url): \(error)")
                return Fail(error: error).eraseToAnyPublisher()
            }
            .retry(2)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    // MARK: - Debug Methods
    
    func testScheduleEndpoint() {
        let today = Date()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MM/dd/yyyy"
        let dateString = dateFormatter.string(from: today)
        
        let url = URL(string: "\(baseURL)/schedule?sportId=1&date=\(dateString)")!
        print("🔍 DEBUG: Testing URL: \(url)")
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("🔍 DEBUG: Network error: \(error)")
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                print("🔍 DEBUG: HTTP Status: \(httpResponse.statusCode)")
            }
            
            if let data = data, let jsonString = String(data: data, encoding: .utf8) {
                print("🔍 DEBUG: Raw response: \(String(jsonString.prefix(1000)))")
            }
        }.resume()
    }
}
