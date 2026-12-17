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
