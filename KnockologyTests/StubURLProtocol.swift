import Foundation
import Testing
@testable import Knockology

/// Parent of every suite that uses `StubURLProtocol`, whose state is shared, so they never overlap.
@Suite(.serialized)
enum StubbedNetworkTests {}

/// Answers requests from a closure so the real request, status, retry, and decoding code runs without the network.
final class StubURLProtocol: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) private static var respond: @Sendable (URLRequest) throws -> (status: Int, body: String) = { _ in (200, "{}") }
    nonisolated(unsafe) private static var requests: [URLRequest] = []
    nonisolated(unsafe) private static var delayedPath: String?
    private static let lock = NSLock()

    /// Requests whose URL contains `delayedPath` are answered 0.3 seconds late.
    static func makeAPI(
        delayedPath: String? = nil,
        respond: @escaping @Sendable (URLRequest) throws -> (status: Int, body: String)
    ) -> MLBStatsAPI {
        lock.withLock {
            self.respond = respond
            self.delayedPath = delayedPath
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
        let (respond, delayedPath) = Self.lock.withLock {
            Self.requests.append(request)
            return (Self.respond, Self.delayedPath)
        }
        if let delayedPath, request.url!.absoluteString.contains(delayedPath) {
            DispatchQueue.global().asyncAfter(deadline: .now() + 0.3) { self.answer(with: respond) }
        } else {
            answer(with: respond)
        }
    }

    private func answer(with respond: @Sendable (URLRequest) throws -> (status: Int, body: String)) {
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
