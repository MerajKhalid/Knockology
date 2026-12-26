// Services/MLBStatsAPI.swift
import Foundation

/// Requests to statsapi.mlb.com. Failures are thrown as `MLBAPIError`, or `CancellationError` when cancelled.
final class MLBStatsAPI: Sendable {
    static let shared = MLBStatsAPI()
    
    private static let maximumAttempts = 3
    private let session: URLSession
    private let baseURL = "https://statsapi.mlb.com/api/v1"
    
    private static var currentSeason: Int {
        Calendar(identifier: .gregorian).component(.year, from: Date())
    }
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    // MARK: - Endpoints
    
    func fetchGames(on date: Date = Date()) async throws -> MLBScheduleResponse {
        let formatter = DateFormatter()
        // Fixed locale, so devices using another calendar or number system still send a valid date.
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "MM/dd/yyyy"
        return try await fetch("/schedule?sportId=1&date=\(formatter.string(from: date))&hydrate=probablePitcher")
    }
    
    func fetchPlayerBattingStats(playerId: Int, season: Int = currentSeason) async throws -> PlayerStatsResponse {
        try await fetch("/people/\(playerId)?hydrate=stats(group=[hitting],type=[season],season=\(season))")
    }
    
    func fetchPitcherStats(pitcherId: Int, season: Int = currentSeason) async throws -> PitcherStatsResponse {
        try await fetch("/people/\(pitcherId)?hydrate=stats(group=[pitching],type=[season],season=\(season))")
    }
    
    func fetchBatterVsPitcherStats(batterId: Int, pitcherId: Int) async throws -> BatterVsPitcherResponse {
        try await fetch("/people/\(batterId)/stats?stats=vsPlayer&opposingPlayerId=\(pitcherId)&group=hitting")
    }
    
    func fetchTeamBullpenStats(teamId: Int, season: Int = currentSeason) async throws -> TeamStatsResponse {
        try await fetch("/teams/\(teamId)/stats?stats=season&season=\(season)&group=pitching")
    }
    
    func fetchPlayerGameLog(playerId: Int, limit: Int = AppConstants.recentGameCount) async throws -> GameLogResponse {
        try await fetch("/people/\(playerId)/stats?stats=gameLog&limit=\(limit)&group=hitting")
    }
    
    func fetchTeamRoster(teamId: Int) async throws -> RosterResponse {
        try await fetch("/teams/\(teamId)/roster")
    }
    
    /// Every team ranked by pitching ERA, best first.
    func fetchAllTeamBullpenRankings() async throws -> [TeamBullpenRanking] {
        let response: TeamsResponse = try await fetch("/teams?sportId=1")
        
        let rankings = try await withThrowingTaskGroup(of: TeamBullpenRanking.self) { group in
            for team in response.teams {
                group.addTask {
                    do {
                        let stats = try await self.fetchTeamBullpenStats(teamId: team.id).stats?.first?.splits.first?.stat
                        return TeamBullpenRanking(teamId: team.id, teamName: team.name, rank: 0, stats: stats ?? .empty)
                    } catch is MLBAPIError {
                        return .empty
                    }
                }
            }
            return try await group.reduce(into: []) { $0.append($1) }
        }
        
        return rankings
            .sorted { $0.stats.era < $1.stats.era }
            .enumerated()
            .map { index, ranking in
                var ranking = ranking
                ranking.rank = index + 1
                return ranking
            }
    }
    
    // MARK: - Requests
    
    private func fetch<Response: Decodable>(_ path: String) async throws -> Response {
        var request = URLRequest(url: URL(string: baseURL + path)!)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("Knockology/1.0", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 30
        
        var attempt = 1
        while true {
            do {
                return try await send(request)
            } catch let error as MLBAPIError where error.isTemporary && attempt < Self.maximumAttempts {
                attempt += 1
            }
        }
    }
    
    private func send<Response: Decodable>(_ request: URLRequest) async throws -> Response {
        do {
            let (data, response) = try await session.data(for: request)
            if let status = (response as? HTTPURLResponse)?.statusCode, !(200..<300).contains(status) {
                throw MLBAPIError.badStatus(status)
            }
            return try JSONDecoder().decode(Response.self, from: data)
        } catch let error as URLError {
            throw error.code == .cancelled ? CancellationError() : MLBAPIError.network(error)
        } catch let error as DecodingError {
            throw MLBAPIError.unreadableResponse(error)
        }
    }
}
