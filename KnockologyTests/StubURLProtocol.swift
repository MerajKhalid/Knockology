import Foundation
import Testing
@testable import Knockology

/// Parent of every suite that uses `StubURLProtocol`, whose state is shared, so they never overlap.
@Suite(.serialized)
enum StubbedNetworkTests {}

/// Answers requests from a closure so the real request, status, retry, and decoding code runs without the network.
final class StubURLProtocol: URLProtocol, @unchecked Sendable {
    typealias Responder = @Sendable (URLRequest) throws -> (status: Int, body: String)

    private struct Stub {
        let respond: Responder
        let delayedPath: String?
        var requests: [URLRequest] = []
    }

    private static let idHeader = "X-Stub-ID"
    private static let lock = NSLock()
    nonisolated(unsafe) private static var stubs: [String: Stub] = [:]
    nonisolated(unsafe) private static var newestID = ""

    /// Each API gets its own stub, so requests left over from an earlier test can't affect the next one.
    /// Requests whose URL contains `delayedPath` are answered 0.3 seconds late.
    static func makeAPI(delayedPath: String? = nil, respond: @escaping Responder) -> MLBStatsAPI {
        let id = UUID().uuidString
        lock.withLock {
            stubs[id] = Stub(respond: respond, delayedPath: delayedPath)
            newestID = id
        }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        configuration.httpAdditionalHeaders = [idHeader: id]
        return MLBStatsAPI(session: URLSession(configuration: configuration))
    }

    /// Every URL requested from the newest API.
    static var requestedURLs: [String] {
        lock.withLock { stubs[newestID]?.requests.compactMap { $0.url?.absoluteString } ?? [] }
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        let id = request.value(forHTTPHeaderField: Self.idHeader) ?? ""
        let stub = Self.lock.withLock {
            Self.stubs[id]?.requests.append(request)
            return Self.stubs[id]
        }
        guard let stub else {
            client?.urlProtocol(self, didFailWithError: URLError(.unknown))
            return
        }
        if let delayedPath = stub.delayedPath, request.url!.absoluteString.contains(delayedPath) {
            DispatchQueue.global().asyncAfter(deadline: .now() + 0.3) { self.answer(with: stub.respond) }
        } else {
            answer(with: stub.respond)
        }
    }

    private func answer(with respond: Responder) {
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
