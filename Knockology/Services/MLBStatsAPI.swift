// Services/MLBStatsAPI.swift
import Foundation
import Combine

class MLBStatsAPI {
    static let shared = MLBStatsAPI()
    private let session = URLSession.shared
    let baseURL = "https://statsapi.mlb.com/api/v1"
    
    private static var currentSeason: Int {
        Calendar.current.component(.year, from: Date())
    }
    
    private init() {}
    
    // MARK: - Main API Calls (NO ERA FALLBACKS)
    
    func fetchTodaysGames() -> AnyPublisher<MLBScheduleResponse, Error> {
        let today = Date()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MM/dd/yyyy"
        let dateString = dateFormatter.string(from: today)
        
        let url = URL(string: "\(baseURL)/schedule?sportId=1&date=\(dateString)&hydrate=probablePitcher")!
        
        return performRequest(url: url, responseType: MLBScheduleResponse.self)
    }
    
    func fetchPlayerBattingStats(playerId: Int, season: Int = currentSeason) -> AnyPublisher<PlayerStatsResponse, Error> {
        let url = URL(string: "\(baseURL)/people/\(playerId)?hydrate=stats(group=[hitting],type=[season],season=\(season))")!
        
        return performRequest(url: url, responseType: PlayerStatsResponse.self)
    }
    
    // CHANGED: NO SEASON FALLBACKS FOR PITCHER STATS - WE WANT REAL ERA OR NOTHING
    func fetchPitcherStats(pitcherId: Int, season: Int = currentSeason) -> AnyPublisher<PitcherStatsResponse, Error> {
        let url = URL(string: "\(baseURL)/people/\(pitcherId)?hydrate=stats(group=[pitching],type=[season],season=\(season))")!
        
        return performRequest(url: url, responseType: PitcherStatsResponse.self)
    }
    
    // KEEP FALLBACKS FOR HISTORICAL DATA (this is fine)
    func fetchBatterVsPitcherStats(batterId: Int, pitcherId: Int) -> AnyPublisher<BatterVsPitcherResponse, Error> {
        let url = URL(string: "\(baseURL)/people/\(batterId)/stats?stats=vsPlayer&opposingPlayerId=\(pitcherId)&group=hitting")!
        
        return performRequest(url: url, responseType: BatterVsPitcherResponse.self)
    }
    
    func fetchTeamBullpenStats(teamId: Int, season: Int = currentSeason) -> AnyPublisher<TeamStatsResponse, Error> {
        let url = URL(string: "\(baseURL)/teams/\(teamId)/stats?stats=season&season=\(season)&group=pitching")!
        
        return performRequest(url: url, responseType: TeamStatsResponse.self)
    }
    
    // KEEP FALLBACKS FOR RECENT PERFORMANCE (this is fine)
    func fetchPlayerGameLog(playerId: Int, limit: Int = AppConstants.recentGameCount) -> AnyPublisher<GameLogResponse, Error> {
        let url = URL(string: "\(baseURL)/people/\(playerId)/stats?stats=gameLog&limit=\(limit)&group=hitting")!
        
        return performRequest(url: url, responseType: GameLogResponse.self)
    }
    
    func fetchTeamRoster(teamId: Int) -> AnyPublisher<RosterResponse, Error> {
        let url = URL(string: "\(baseURL)/teams/\(teamId)/roster")!
        
        return performRequest(url: url, responseType: RosterResponse.self)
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
        request.setValue("Knockology/1.0", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 30.0
        
        return session.dataTaskPublisher(for: request)
            .map(\.data)
            .decode(type: T.self, decoder: JSONDecoder())
            .retry(2)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}
