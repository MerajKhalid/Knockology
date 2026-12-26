// Services/MLBStatsAPI.swift
import Foundation

/// Requests to statsapi.mlb.com. Failures are thrown as `MLBAPIError`, or `CancellationError` when cancelled.
final class MLBStatsAPI: Sendable {
    static let shared = MLBStatsAPI()
    
    private static let maximumAttempts = 3
    private let session: URLSession
    private let baseURL = "https://statsapi.mlb.com/api/v1"
    
    private static var currentSeason: Int {
        Calendar(identifier: .gregorian).component(.year, from: GameDay.current)
    }
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    // MARK: - Endpoints
    
    func fetchGames(on date: Date = GameDay.current) async throws -> MLBScheduleResponse {
        let formatter = DateFormatter()
        // Fixed locale, so devices using another calendar or number system still send a valid date.
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "MM/dd/yyyy"
        return try await fetch("/schedule?sportId=1&date=\(formatter.string(from: date))&hydrate=probablePitcher")
    }
    
    /// Season stats, recent games, and history against the pitcher for every batter, in one request.
    /// Batters the API doesn't know are missing from the result, which can be in any order.
    func fetchBatters(
        ids: [Int],
        facing pitcherId: Int,
        season: Int = currentSeason,
        recentGames: Int = AppConstants.recentGameCount
    ) async throws -> [BatterInfo] {
        let response: BattersResponse? = try await fetchPeople(
            ids,
            stats: "group=[hitting],type=[season,gameLog,vsPlayer],season=\(season)"
                + ",opposingPlayerId=\(pitcherId),limit=\(recentGames)"
        )
        return response?.people ?? []
    }
    
    /// Season stats for every pitcher, in one request and in any order.
    func fetchPitchers(ids: [Int], season: Int = currentSeason) async throws -> [PitcherInfo] {
        let response: PitcherStatsResponse? = try await fetchPeople(
            ids,
            stats: "group=[pitching],type=[season],season=\(season)"
        )
        return response?.people ?? []
    }
    
    func fetchTeamRoster(teamId: Int) async throws -> RosterResponse {
        try await fetch("/teams/\(teamId)/roster")
    }
    
    /// Every team's relief pitching, ranked by ERA, best first. Starters are not included.
    func fetchAllTeamBullpenRankings(season: Int = currentSeason) async throws -> [TeamBullpenRanking] {
        let response: TeamStatsResponse = try await fetch(
            "/teams/stats?stats=statSplits&sitCodes=rp&season=\(season)&group=pitching&sportIds=1"
        )
        
        return (response.stats?.first?.splits ?? [])
            .filter { $0.stat.inningsPitched > 0 }
            .sorted { $0.stat.era < $1.stat.era }
            .enumerated()
            .map { index, split in
                TeamBullpenRanking(teamId: split.team.id, teamName: split.team.name, rank: index + 1, stats: split.stat)
            }
    }
    
    // MARK: - Requests
    
    /// Returns nil without a request when there are no ids.
    private func fetchPeople<Response: Decodable>(_ ids: [Int], stats: String) async throws -> Response? {
        guard !ids.isEmpty else { return nil }
        let idList = ids.map(String.init).joined(separator: ",")
        return try await fetch("/people?personIds=\(idList)&hydrate=stats(\(stats))")
    }
    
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
