// Services/MatchupLoader.swift
import Foundation

/// The raw API data behind one batter-versus-pitcher matchup.
struct MatchupData: Sendable {
    let rosterPlayer: RosterPlayer
    let batterTeam: BasicTeam
    let batter: BatterInfo
    let probablePitcher: ProbablePitcher
    let pitcherTeam: BasicTeam
    /// Nil when the pitcher's stats could not be loaded.
    let pitcher: PitcherInfo?
}

/// Downloads everything needed to build a day's matchups.
struct MatchupLoader: Sendable {
    let api: MLBStatsAPI
    
    /// Teams loaded at the same time, so a full day doesn't flood the API or a slow connection.
    private static let teamLimit = 8
    
    /// One team's batters and the pitcher they face.
    private struct Lineup: Sendable {
        let team: BasicTeam
        let pitcher: ProbablePitcher
        let pitcherTeam: BasicTeam
    }
    
    /// Throws if the schedule, any roster, or any team's batter stats fail. Missing pitcher stats don't stop the load.
    func loadMatchupData(on day: Date = GameDay.current) async throws -> [MatchupData] {
        let games = try await api.fetchGames(on: day).dates.first?.games ?? []
        // A resumed game can be listed twice; the same team facing the same pitcher is one set of matchups.
        var seen = Set<[Int]>()
        let lineups = games.flatMap(Self.lineups).filter { seen.insert([$0.team.id, $0.pitcher.id]).inserted }
        let pitcherIds = Set(lineups.map(\.pitcher.id)).sorted()
        
        async let pitchers = try? api.fetchPitchers(ids: pitcherIds)
        let teams = try await lineups.concurrentMap(limit: Self.teamLimit) { lineup in
            (lineup, try await loadBatters(in: lineup))
        }
        let pitchersById = Dictionary((await pitchers ?? []).map { ($0.id, $0) }) { first, _ in first }
        
        return teams.flatMap { lineup, batters in
            batters.map { rosterPlayer, batter in
                MatchupData(
                    rosterPlayer: rosterPlayer,
                    batterTeam: lineup.team,
                    batter: batter,
                    probablePitcher: lineup.pitcher,
                    pitcherTeam: lineup.pitcherTeam,
                    pitcher: pitchersById[lineup.pitcher.id]
                )
            }
        }
    }
    
    /// Scheduled, pre-game, in progress, warmup, final, and delayed-start games.
    private static let usableStatuses: Set<String> = ["S", "P", "I", "W", "F", "PW"]
    
    /// Both teams' lineups, or none until both pitchers are announced.
    private static func lineups(for game: Game) -> [Lineup] {
        guard usableStatuses.contains(game.status.statusCode),
              let awayPitcher = game.teams.away.probablePitcher,
              let homePitcher = game.teams.home.probablePitcher else {
            return []
        }
        let away = game.teams.away.team
        let home = game.teams.home.team
        return [
            Lineup(team: home, pitcher: awayPitcher, pitcherTeam: away),
            Lineup(team: away, pitcher: homePitcher, pitcherTeam: home)
        ]
    }
    
    /// Batters in roster order, without any the API has no data for.
    private func loadBatters(in lineup: Lineup) async throws -> [(RosterPlayer, BatterInfo)] {
        let roster = try await api.fetchTeamRoster(teamId: lineup.team.id).roster
            .filter { $0.position.type != "Pitcher" }
        let batters = try await api.fetchBatters(ids: roster.map(\.person.id), facing: lineup.pitcher.id)
        let battersById = Dictionary(batters.map { ($0.id, $0) }) { first, _ in first }
        
        return roster.compactMap { player in
            battersById[player.person.id].map { (player, $0) }
        }
    }
}

extension Array where Element: Sendable {
    /// Transforms up to `limit` elements at the same time and returns the results in the original order.
    func concurrentMap<Result: Sendable>(
        limit: Int,
        _ transform: @escaping @Sendable (Element) async throws -> Result
    ) async throws -> [Result] {
        try await withThrowingTaskGroup(of: (Int, Result).self) { group in
            var waiting = enumerated().makeIterator()
            func startNext() {
                guard let (index, element) = waiting.next() else { return }
                group.addTask { (index, try await transform(element)) }
            }
            
            for _ in 0..<limit { startNext() }
            var results = [Result?](repeating: nil, count: count)
            while let (index, result) = try await group.next() {
                results[index] = result
                startNext()
            }
            return results.compactMap { $0 }
        }
    }
}
