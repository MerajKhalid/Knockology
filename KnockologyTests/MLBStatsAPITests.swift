import Foundation
import Testing
@testable import Knockology

/// Answers requests from a closure so the real request, status, retry, and decoding code runs without the network.
final class StubURLProtocol: URLProtocol {
    nonisolated(unsafe) private static var respond: (URLRequest) throws -> (status: Int, body: String) = { _ in (200, "{}") }
    nonisolated(unsafe) private static var requests: [URLRequest] = []
    private static let lock = NSLock()

    static func makeAPI(respond: @escaping (URLRequest) throws -> (status: Int, body: String)) -> MLBStatsAPI {
        lock.withLock {
            self.respond = respond
            requests = []
        }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return MLBStatsAPI(session: URLSession(configuration: configuration))
    }

    static var requestedURLs: [String] {
        lock.withLock { requests.compactMap { $0.url?.absoluteString } }
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        let respond = Self.lock.withLock {
            Self.requests.append(request)
            return Self.respond
        }
        do {
            let (status, body) = try respond(request)
            let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: Data(body.utf8))
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }
}

@Suite(.serialized)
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

    @Test func ranksTeamsByPitchingERA() async throws {
        let api = StubURLProtocol.makeAPI { request in
            let url = request.url!.absoluteString
            if url.contains("/teams?") { return (200, #"{"teams":[{"id":1,"name":"One"},{"id":2,"name":"Two"}]}"#) }
            let era = url.contains("/teams/1/") ? "4.50" : "3.10"
            return (200, #"{"stats":[{"splits":[{"stat":{"era":"\#(era)"}}]}]}"#)
        }
        let rankings = try await api.fetchAllTeamBullpenRankings()
        #expect(rankings.map(\.teamName) == ["Two", "One"])
        #expect(rankings.map(\.rank) == [1, 2])
    }
}
