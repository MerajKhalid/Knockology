import Foundation
import Testing
@testable import Knockology

extension StubbedNetworkTests {
struct MLBStatsAPITests {
    @Test func decodesSuccessfulResponse() async throws {
        let api = StubURLProtocol.makeAPI { _ in
            (200, #"{"roster":[{"person":{"id":7,"fullName":"A Batter"},"position":{"code":"2","name":"Catcher","type":"Catcher","abbreviation":"C"}}]}"#)
        }
        let roster = try await api.fetchTeamRoster(teamId: 5).roster
        #expect(roster.map(\.person.id) == [7])
        #expect(StubURLProtocol.requestedURLs == ["https://statsapi.mlb.com/api/v1/teams/5/roster"])
    }

    @Test func missingPageFailsWithoutRetrying() async {
        // The body decodes fine, so only the status can reveal the failure.
        let api = StubURLProtocol.makeAPI { _ in (404, #"{"roster":[]}"#) }
        await #expect { try await api.fetchTeamRoster(teamId: 5) } throws: {
            if case MLBAPIError.badStatus(404) = $0 { true } else { false }
        }
        #expect(StubURLProtocol.requestedURLs.count == 1)
    }

    @Test(arguments: [429, 503])
    func temporaryServerFailureIsTriedThreeTimes(status: Int) async {
        let api = StubURLProtocol.makeAPI { _ in (status, #"{"roster":[]}"#) }
        await #expect { try await api.fetchTeamRoster(teamId: 5) } throws: {
            if case MLBAPIError.badStatus(status) = $0 { true } else { false }
        }
        #expect(StubURLProtocol.requestedURLs.count == 3)
    }

    @Test func recoversWhenRetrySucceeds() async throws {
        let api = StubURLProtocol.makeAPI { _ in
            if StubURLProtocol.requestedURLs.count == 1 { throw URLError(.networkConnectionLost) }
            return (200, #"{"roster":[]}"#)
        }
        #expect(try await api.fetchTeamRoster(teamId: 5).roster.isEmpty)
        #expect(StubURLProtocol.requestedURLs.count == 2)
    }

    @Test func offlineReportsNetworkError() async {
        let api = StubURLProtocol.makeAPI { _ in throw URLError(.notConnectedToInternet) }
        await #expect { try await api.fetchTeamRoster(teamId: 5) } throws: {
            if case MLBAPIError.network(let error) = $0 { error.code == .notConnectedToInternet } else { false }
        }
    }

    @Test func unreadableResponseFailsWithoutRetrying() async {
        let api = StubURLProtocol.makeAPI { _ in (200, "<html>") }
        await #expect { try await api.fetchTeamRoster(teamId: 5) } throws: {
            if case MLBAPIError.unreadableResponse = $0 { true } else { false }
        }
        #expect(StubURLProtocol.requestedURLs.count == 1)
    }

    @Test func cancelledRequestIsNotReportedAsNetworkError() async {
        let api = StubURLProtocol.makeAPI { _ in throw URLError(.cancelled) }
        await #expect(throws: CancellationError.self) { try await api.fetchTeamRoster(teamId: 5) }
        #expect(StubURLProtocol.requestedURLs.count == 1)
    }

    @Test func scheduleRequestsTheGivenDay() async throws {
        let api = StubURLProtocol.makeAPI { _ in (200, #"{"dates":[]}"#) }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        let day = try #require(calendar.date(from: DateComponents(year: 2026, month: 7, day: 4, hour: 12)))
        _ = try await api.fetchGames(on: day)
        #expect(StubURLProtocol.requestedURLs.first?.contains("date=07/04/2026") == true)
    }

    @Test func ranksBullpensByERAAndSkipsTeamsWithoutInnings() async throws {
        let api = StubURLProtocol.makeAPI { _ in
            (200, #"""
            {"stats":[{"splits":[
            {"team":{"id":1,"name":"One"},"stat":{"era":"4.50","inningsPitched":"10.0"}},
            {"team":{"id":2,"name":"Two"},"stat":{"era":"3.10","inningsPitched":"12.0"}},
            {"team":{"id":3,"name":"Three"},"stat":{"era":"-.--","inningsPitched":"0.0"}}]}]}
            """#)
        }
        let rankings = try await api.fetchAllTeamBullpenRankings()
        #expect(rankings.map(\.teamName) == ["Two", "One"])
        #expect(rankings.map(\.rank) == [1, 2])
    }
}
}
