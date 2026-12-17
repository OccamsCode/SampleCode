//
//  NewsClientTests.swift
//  AppTests
//

import XCTest
@testable import Poppify
@testable import Occcam_News

final class NewsClientTests: XCTestCase {

    func test_Request_GoesToGNewsWithTheKey() async throws {
        let client = NewsClient(apiKey: "test-key")
        let environment = client.environment

        let request = try XCTUnwrap(URLRequest(request: TopHeadlinesRequest(.general), in: environment))
        let url = try XCTUnwrap(request.url)
        let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))

        XCTAssertEqual(components.scheme, "https")
        XCTAssertEqual(components.host, "gnews.io")
        XCTAssertEqual(components.queryItems?.first { $0.name == "apikey" }?.value, "test-key")
    }
}
