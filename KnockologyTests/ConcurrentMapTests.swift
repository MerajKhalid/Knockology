import Foundation
import Testing
@testable import Knockology

struct ConcurrentMapTests {
    private actor Counter {
        private var running = 0
        private(set) var most = 0

        func start() {
            running += 1
            most = max(most, running)
        }

        func finish() { running -= 1 }
    }

    @Test func runsUpToTheLimitAndKeepsOrder() async throws {
        let counter = Counter()
        let results = try await Array(0..<12).concurrentMap(limit: 3) { number in
            await counter.start()
            // Later elements finish first, so order must come from the input.
            try await Task.sleep(for: .milliseconds(60 - number * 4))
            await counter.finish()
            return number * 2
        }
        #expect(results == (0..<12).map { $0 * 2 })
        #expect(await counter.most == 3)
    }

    @Test func emptyInputGivesEmptyOutput() async throws {
        let results = try await [Int]().concurrentMap(limit: 3) { $0 }
        #expect(results.isEmpty)
    }
}
