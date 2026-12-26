import Foundation
import Testing
@testable import Knockology

extension StubbedNetworkTests {
/// Loads one made-up game: Away (pitcher 100, batters 11 and 12) at Home (pitcher 200, batter 21).
@MainActor
struct DataManagerTests {
    nonisolated private static let responses: [(path: String, body: String)] = [
        ("/schedule?", #"""
        {"dates":[{"games":[
        {"gamePk":1,"status":{"statusCode":"S","detailedState":"Scheduled"},"teams":{
        "away":{"team":{"id":10,"name":"Away"},"probablePitcher":{"id":100,"fullName":"Away Pitcher"}},
        "home":{"team":{"id":20,"name":"Home"},"probablePitcher":{"id":200,"fullName":"Home Pitcher"}}}},
        {"gamePk":2,"status":{"statusCode":"S","detailedState":"Scheduled"},"teams":{
        "away":{"team":{"id":30,"name":"Skipped"}},
        "home":{"team":{"id":40,"name":"Skipped Too"},"probablePitcher":{"id":400,"fullName":"Unused"}}}}]}]}
        """#),
        ("/teams/stats?stats=statSplits&sitCodes=rp&", #"""
        {"stats":[{"splits":[{"team":{"id":10,"name":"Away"},"stat":{"era":"5.00","whip":"1.40","hits":600,"inningsPitched":"550.0","hitsPer9Inn":"9.82"}},
        {"team":{"id":20,"name":"Home"},"stat":{"era":"3.00","whip":"1.10","hits":480,"inningsPitched":"560.0","hitsPer9Inn":"7.71"}}]}]}
        """#),
        ("/teams/10/roster", #"""
        {"roster":[{"person":{"id":11,"fullName":"B11"},"position":{"type":"Infielder"}},
        {"person":{"id":12,"fullName":"B12"},"position":{"type":"Outfielder"}}]}
        """#),
        ("/teams/20/roster", #"""
        {"roster":[{"person":{"id":21,"fullName":"B21"},"position":{"type":"Catcher"}},
        {"person":{"id":200,"fullName":"Home Pitcher"},"position":{"type":"Pitcher"}}]}
        """#),
        ("/people?personIds=100,200&", #"""
        {"people":[
        {"id":200,"fullName":"Home Pitcher","stats":[{"splits":[{"stat":{"era":"0.00","whip":"1.01","inningsPitched":"3.0"}}]}]},
        {"id":100,"fullName":"Away Pitcher","stats":[{"splits":[{"stat":{"era":"4.10","whip":"1.25","inningsPitched":"90.0","wins":8}}]}]}]}
        """#),
        // Out of roster order, as the API may answer.
        ("/people?personIds=11,12&", #"""
        {"people":[{"id":12,"fullName":"Batter 12"},
        {"id":11,"fullName":"Batter 11","stats":[
        {"type":{"displayName":"season"},"splits":[{"stat":{"avg":".250"}}]},
        {"type":{"displayName":"vsPlayer"},"splits":[
        {"batter":{"id":11,"fullName":"B"},"pitcher":{"id":200,"fullName":"P"},"stat":{"atBats":6,"hits":2,"homeRuns":1,"slg":".833"}},
        {"batter":{"id":11,"fullName":"B"},"pitcher":{"id":200,"fullName":"P"},"stat":{"atBats":4,"hits":2,"homeRuns":0,"slg":".500"}},
        {"batter":{"id":11,"fullName":"B"},"pitcher":{"id":999,"fullName":"Other"},"stat":{"atBats":50,"hits":50,"homeRuns":9}}]}]}]}
        """#),
        // Season stats come last, so they must be found by type and not by position.
        ("/people?personIds=21&", #"""
        {"people":[{"id":21,"fullName":"Batter 21","stats":[
        {"type":{"displayName":"gameLog"},"splits":[{"stat":{"atBats":4,"hits":2}},{"stat":{"atBats":4,"hits":1}}]},
        {"type":{"displayName":"vsPlayerTotal"},"splits":[{"batter":{"id":21,"fullName":"B"},"pitcher":{"id":100,"fullName":"P"},
        "stat":{"atBats":12,"hits":5,"homeRuns":1,"avg":".417","slg":".750"}}]},
        {"type":{"displayName":"season"},"splits":[{"stat":{"avg":".310","homeRuns":20}}]}]}]}
        """#),
    ]

    private func makeManager(
        failing: [String] = [],
        replacing: [String: String] = [:],
        delayedPath: String? = nil
    ) throws -> DataManager {
        let api = StubURLProtocol.makeAPI(delayedPath: delayedPath) { request in
            let url = request.url!.absoluteString
            if failing.contains(where: url.contains) { return (404, "{}") }
            if let match = replacing.first(where: { url.contains($0.key) }) { return (200, match.value) }
            guard let match = Self.responses.first(where: { url.contains($0.path) }) else { return (404, "{}") }
            return (200, match.body)
        }
        // An empty store of its own, so tests never touch the app's cache.
        let suite = "DataManagerTests"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        return DataManager(api: api, cacheManager: CacheManager(userDefaults: defaults))
    }

    private func load(_ manager: DataManager) async throws {
        manager.loadTodaysMatchups()
        #expect(manager.isLoading)
        let deadline = Date().addingTimeInterval(10)
        while manager.isLoading {
            try #require(Date() < deadline, "Loading never finished")
            try await Task.sleep(for: .milliseconds(10))
        }
    }

    private func matchup(_ batterID: Int, in manager: DataManager) throws -> Matchup {
        try #require(manager.matchups.first { $0.batter.id == batterID })
    }

    @Test func pairsEachTeamsBattersWithTheOpposingPitcher() async throws {
        let manager = try makeManager()
        try await load(manager)
        let pairs = Set(manager.matchups.map { "\($0.batter.id)-\($0.pitcher.id)" })
        #expect(pairs == ["21-100", "11-200", "12-200"])
        #expect(manager.matchups.count == 3)
        #expect(manager.error == nil)
        #expect(manager.lastUpdated != nil)
    }

    @Test func fillsMatchupFromEveryResponse() async throws {
        let manager = try makeManager()
        try await load(manager)
        let matchup = try matchup(21, in: manager)
        #expect(matchup.batter.name == "Batter 21")
        #expect(matchup.batter.team == "Home")
        #expect(matchup.batter.position == "C")
        #expect(matchup.batter.battingAverage == 0.310)
        #expect(matchup.batter.homeRuns == 20)
        #expect(matchup.pitcher.team == "Away")
        #expect(matchup.pitcher.era == 4.10)
        #expect(matchup.pitcher.wins == 8)
        #expect(matchup.historicalStats.atBats == 12)
        #expect(matchup.historicalStats.sluggingPercentage == 0.750)
        #expect(matchup.recentPerformance.games == 2)
        #expect(matchup.recentPerformance.average == 0.375)
        #expect(matchup.recentPerformance.gameLog?.map(\.hits) == [2, 1])
    }

    @Test func historyWithoutTotalAddsUpSeasonsForThisPitcherOnly() async throws {
        let manager = try makeManager()
        try await load(manager)
        let history = try matchup(11, in: manager).historicalStats
        #expect(history.atBats == 10)
        #expect(history.hits == 4)
        #expect(history.homeRuns == 1)
        #expect(history.battingAverage == 0.4)
        // 5 bases in 6 at-bats plus 2 in 4.
        #expect(abs(history.sluggingPercentage - 0.7) < 0.001)
    }

    @Test func missingOptionalStatsKeepTheMatchup() async throws {
        let manager = try makeManager(failing: ["/people?personIds=100,200&"])
        try await load(manager)
        let withoutPitcherStats = try matchup(21, in: manager)
        #expect(withoutPitcherStats.pitcher.name == "Away Pitcher")
        #expect(withoutPitcherStats.pitcher.era == nil)
        #expect(withoutPitcherStats.pitcher.whip == nil)
        let withoutBatterStats = try matchup(12, in: manager)
        #expect(withoutBatterStats.historicalStats.atBats == 0)
        #expect(withoutBatterStats.recentPerformance.games == 0)
        #expect(manager.error == nil)
    }

    @Test func batterUnknownToTheAPIIsLeftOut() async throws {
        let manager = try makeManager(replacing: ["/people?personIds=11,12&": #"{"people":[{"id":11,"fullName":"Batter 11"}]}"#])
        try await load(manager)
        #expect(Set(manager.matchups.map(\.batter.id)) == [21, 11])
        #expect(manager.error == nil)
    }

    /// One request covers a whole team, so hiding its failure would silently drop every batter.
    @Test func batterStatsFailureIsReported() async throws {
        let manager = try makeManager(failing: ["/people?personIds=11,12&"])
        try await load(manager)
        #expect(manager.matchups.isEmpty)
        #expect(manager.error is MLBAPIError)
    }

    @Test func requestsStatsOncePerTeamAndOnceForAllPitchers() async throws {
        let manager = try makeManager()
        try await load(manager)
        let people = StubURLProtocol.requestedURLs.filter { $0.contains("/people") }
        #expect(people.count == 3)
        #expect(StubURLProtocol.requestedURLs.count == 7)
    }

    @Test func batchKeepsRosterOrder() async throws {
        let manager = try makeManager()
        try await load(manager)
        #expect(manager.matchups.map(\.batter.id) == [21, 11, 12])
    }

    @Test func rosterFailureIsReported() async throws {
        let manager = try makeManager(failing: ["/teams/20/roster"])
        try await load(manager)
        #expect(manager.matchups.isEmpty)
        #expect(manager.error is MLBAPIError)
        #expect(manager.lastUpdated == nil)
    }

    @Test func dayWithoutGamesLoadsNothing() async throws {
        let manager = try makeManager(replacing: ["/schedule?": #"{"dates":[]}"#])
        try await load(manager)
        #expect(manager.matchups.isEmpty)
        #expect(manager.error == nil)
        #expect(manager.lastUpdated != nil)
    }

    @Test func loadingAgainReplacesTheEarlierLoad() async throws {
        let manager = try makeManager(delayedPath: "/schedule?")
        manager.loadTodaysMatchups()
        try await Task.sleep(for: .milliseconds(100))
        try await load(manager)
        #expect(manager.matchups.count == 3)
        #expect(manager.error == nil)
    }

    @Test func loadIfNeededKeepsRecentMatchups() async throws {
        let manager = try makeManager()
        try await load(manager)
        manager.loadIfNeeded()
        #expect(!manager.isLoading)
    }

    @Test func loadIfNeededDoesNotRestartALoad() async throws {
        let manager = try makeManager(delayedPath: "/schedule?")
        manager.loadIfNeeded()
        try await Task.sleep(for: .milliseconds(100))
        manager.loadIfNeeded()
        try await Task.sleep(for: .milliseconds(100))
        #expect(StubURLProtocol.requestedURLs.count { $0.contains("/schedule?") } == 1)
    }

    @Test func loadIfNeededReplacesOldMatchups() async throws {
        let manager = try makeManager()
        try await load(manager)
        manager.loadIfNeeded(now: Date().addingTimeInterval(AppConstants.matchupLifetime + 1))
        #expect(manager.isLoading)
    }

    @Test func loadIfNeededTriesAgainAfterAFailure() async throws {
        let manager = try makeManager(failing: ["/schedule?"])
        try await load(manager)
        #expect(manager.error != nil)
        manager.loadIfNeeded()
        #expect(manager.isLoading)
    }

    @Test func scorelessPitcherKeepsZeroERA() async throws {
        let manager = try makeManager()
        try await load(manager)
        #expect(try matchup(11, in: manager).pitcher.era == 0)
    }

    @Test func bullpenUsesReliefPitchingEvenWhenItArrivesLast() async throws {
        let manager = try makeManager(delayedPath: "/teams/stats?")
        try await load(manager)
        let away = try #require(try matchup(21, in: manager).bullpenStats)
        #expect(away.rank == 2)
        #expect(away.era == 5.0)
        #expect(away.hitsPerNineInnings == 9.82)
        #expect(try matchup(11, in: manager).bullpenStats?.rank == 1)
    }

    @Test func unavailableBullpenStatsAreNeutral() async throws {
        let manager = try makeManager(failing: ["/teams/stats?"])
        try await load(manager)
        let matchup = try matchup(21, in: manager)
        #expect(matchup.bullpenStats == nil)
        #expect(matchup.calculatedScore.components.bullpenScore == 50)
    }
}
}
