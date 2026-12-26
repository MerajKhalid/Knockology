// Services/MatchupLoader.swift
import Foundation

/// The raw API data behind one batter-versus-pitcher matchup.
struct MatchupData: Sendable {
    let rosterPlayer: RosterPlayer
    let batterTeam: BasicTeam
    let batterStats: PlayerStatsResponse
    let probablePitcher: ProbablePitcher
    let pitcherTeam: BasicTeam
    /// The optional responses are nil when their request failed.
    let pitcherStats: PitcherStatsResponse?
    let history: BatterVsPitcherResponse?
    let gameLog: GameLogResponse?
}

/// Downloads everything needed to build a day's matchups.
struct MatchupLoader: Sendable {
    let api: MLBStatsAPI
    
    /// Throws if the schedule or any roster fails. Missing pitcher, history, or game log stats don't stop the load.
    func loadMatchupData() async throws -> [MatchupData] {
        let games = try await api.fetchGames().dates.first?.games ?? []
        
        return try await games.concurrentMap { game -> [MatchupData] in
            guard Self.usableStatuses.contains(game.status.statusCode),
                  let awayPitcher = game.teams.away.probablePitcher,
                  let homePitcher = game.teams.home.probablePitcher else {
                return []
            }
            let away = game.teams.away.team
            let home = game.teams.home.team
            async let homeBatters = loadBatters(of: home, facing: awayPitcher, from: away)
            async let awayBatters = loadBatters(of: away, facing: homePitcher, from: home)
            return try await homeBatters + awayBatters
        }
        .flatMap { $0 }
    }
    
    /// Scheduled, pre-game, in progress, warmup, final, and delayed-start games.
    private static let usableStatuses: Set<String> = ["S", "P", "I", "W", "F", "PW"]
    
    private func loadBatters(
        of team: BasicTeam,
        facing pitcher: ProbablePitcher,
        from pitcherTeam: BasicTeam
    ) async throws -> [MatchupData] {
        async let pitcherStats = try? api.fetchPitcherStats(pitcherId: pitcher.id)
        let batters = try await api.fetchTeamRoster(teamId: team.id).roster
            .filter { $0.position.type != "Pitcher" }
        let loadedPitcherStats = await pitcherStats
        
        return try await batters.concurrentMap { batter -> MatchupData? in
            let batterId = batter.person.id
            async let history = try? api.fetchBatterVsPitcherStats(batterId: batterId, pitcherId: pitcher.id)
            async let gameLog = try? api.fetchPlayerGameLog(playerId: batterId)
            guard let batterStats = try? await api.fetchPlayerBattingStats(playerId: batterId) else { return nil }
            
            return await MatchupData(
                rosterPlayer: batter,
                batterTeam: team,
                batterStats: batterStats,
                probablePitcher: pitcher,
                pitcherTeam: pitcherTeam,
                pitcherStats: loadedPitcherStats,
                history: history,
                gameLog: gameLog
            )
        }
        .compactMap { $0 }
    }
}

extension Array where Element: Sendable {
    /// Transforms every element at the same time and returns the results in the original order.
    func concurrentMap<Result: Sendable>(
        _ transform: @escaping @Sendable (Element) async throws -> Result
    ) async throws -> [Result] {
        try await withThrowingTaskGroup(of: (Int, Result).self) { group in
            for (index, element) in enumerated() {
                group.addTask { (index, try await transform(element)) }
            }
            var results = [Result?](repeating: nil, count: count)
            for try await (index, result) in group {
                results[index] = result
            }
            return results.compactMap { $0 }
        }
    }
}
