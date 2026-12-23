//
//  Mocks.swift
//  AppTests
//
//  Created by Brian Munjoma on 20/11/2023.
//

import Foundation
@testable import Poppify
@testable import Occcam_News

class MockEnvironment: EnvironmentType {

    var scheme: HTTP.Scheme = .unsecure
    var endpoint: String = ""
    var additionalHeaders: [String: String] = [:]
    var port: Int?
    var secret: Secret?
    var basePath: String?

}

class MockURLSession: AsyncURLSessionType {

    var data = Data()
    var response = URLResponse()
    var error: Error?

    func asyncData(for request: URLRequest) async throws -> DataResponse {
        if let error { throw error }
        return (data, response)
    }

}

/// Answers every request with the data, status code or error set on it.
struct MockClient: AsyncHTTPClient, Sendable {

    var environment: EnvironmentType { MockEnvironment() }
    var urlSession: AsyncURLSessionType { MockURLSession() }

    var data = Data()
    var statusCode = 200
    var error: MockError?

    func asyncRequest(with request: Requestable) async throws -> HTTPClientResponse {
        if let error { throw error }
        let response = HTTPURLResponse(url: URL(string: "https://example.com")!,
                                       statusCode: statusCode,
                                       httpVersion: nil,
                                       headerFields: nil)!
        return (data, response)
    }

}

enum MockError: Error {
    case err
}

enum MockResponse {
    static let headlines = Data("""
    {
        "totalArticles": 1,
        "articles": [{
            "id": "1",
            "title": "title",
            "description": "description",
            "content": "content",
            "url": "https://www.example.com/article",
            "image": null,
            "publishedAt": "2023-11-15T11:35:55Z",
            "source": { "name": "name", "url": "https://www.example.com" }
        }]
    }
    """.utf8)
}

/// Answers like GNews's Free plan: 429 when a request starts less than a second after the last one.
/// It records what was requested, and needs no network.
struct RateLimitedClient: AsyncHTTPClient, Sendable {

    private actor Log {
        private(set) var requested: [String] = []
        private(set) var rejectedCount = 0
        private var lastRequest: ContinuousClock.Instant?

        /// Returns the status code to answer with
        func record(_ name: String) -> Int {
            let now = ContinuousClock.now
            let isTooSoon = lastRequest.map { now - $0 < .seconds(1) } ?? false
            lastRequest = now
            requested.append(name)
            if isTooSoon { rejectedCount += 1 }
            return isTooSoon ? 429 : 200
        }
    }

    private let log = Log()

    var environment: EnvironmentType { MockEnvironment() }
    var urlSession: AsyncURLSessionType { MockURLSession() }

    /// The category or search term of each request, in order
    var requested: [String] { get async { await log.requested } }
    var rejectedCount: Int { get async { await log.rejectedCount } }

    func asyncRequest(with request: Requestable) async throws -> HTTPClientResponse {
        let statusCode = await log.record(request.parameters.first?.value ?? "")
        return try await MockClient(data: MockResponse.headlines, statusCode: statusCode)
            .asyncRequest(with: request)
    }
}

/// Lets requests through until the test holds them back, so a test doesn't depend on how fast the Mac is.
actor ControlledSpacer: RequestSpacing {

    private var isHolding = false
    /// How many requests have asked to start, including any cancelled while waiting
    private(set) var askedCount = 0

    func holdRequests() { isHolding = true }
    func releaseRequests() { isHolding = false }

    func waitForTurn() async throws {
        askedCount += 1
        while isHolding {
            try await Task.sleep(for: .milliseconds(10))
        }
        try Task.checkCancellation()
    }
}
