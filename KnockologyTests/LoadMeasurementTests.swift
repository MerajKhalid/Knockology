import Foundation
import Testing
@testable import Knockology

/// Times a real day's load against the live API. Skipped unless a day is given; run it on its own:
/// `TEST_RUNNER_MEASURE_DAY=2026-07-04 xcodebuild ... -only-testing:KnockologyTests/LoadMeasurementTests test`
struct LoadMeasurementTests {
    private static let day = ProcessInfo.processInfo.environment["MEASURE_DAY"]

    @Test(.enabled(if: day != nil)) func measureFullLoad() async throws {
        UserDefaults.standard.register(defaults: [GameDay.overrideKey: Self.day!])
        let recorder = RequestRecorder()
        let configuration = URLSessionConfiguration.default
        configuration.urlCache = nil
        let api = MLBStatsAPI(session: URLSession(configuration: configuration, delegate: recorder, delegateQueue: nil))
        let clock = ContinuousClock()

        let start = clock.now
        let rankings = try await api.fetchAllTeamBullpenRankings()
        let data = try await MatchupLoader(api: api).loadMatchupData()
        let loaded = clock.now
        let matchups = data.map(MatchupBuilder(bullpenRankings: rankings).matchup)
        let built = clock.now

        let missingPitcher = data.count { $0.pitcher == nil }
        print("MEASURED download=\(start.duration(to: loaded)) build=\(loaded.duration(to: built))",
              "matchups=\(matchups.count) missingPitcher=\(missingPitcher)",
              recorder.summary)
        #expect(!matchups.isEmpty)

        let cache = CacheManager(directory: .temporaryDirectory.appending(path: "LoadMeasurement"))
        let saving = clock.now
        try await cache.saveMatchups(matchups, for: GameDay.current, at: Date())
        let saved = clock.now
        let restored = await cache.savedMatchups(for: GameDay.current)
        print("MEASURED save=\(saving.duration(to: saved)) restore=\(saved.duration(to: clock.now))")
        #expect(restored?.matchups == matchups)
        cache.clear()
    }
}

/// Counts requests, failures, and bytes received.
private final class RequestRecorder: NSObject, URLSessionTaskDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var requests = 0
    private var failures = 0
    private var bytes: Int64 = 0

    var summary: String {
        lock.withLock { "requests=\(requests) failures=\(failures) receivedKB=\(bytes / 1000)" }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didFinishCollecting metrics: URLSessionTaskMetrics) {
        let status = (task.response as? HTTPURLResponse)?.statusCode ?? 0
        lock.withLock {
            requests += 1
            failures += (200..<300).contains(status) ? 0 : 1
            bytes += metrics.transactionMetrics.reduce(0) { $0 + $1.countOfResponseBodyBytesReceived }
        }
    }
}
