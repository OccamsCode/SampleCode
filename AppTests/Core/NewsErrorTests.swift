//
//  NewsErrorTests.swift
//  AppTests
//

import XCTest
@testable import Occcam_News

/// The error screen shows these messages.
final class NewsErrorTests: XCTestCase {

    func test_UnhandledStatusCode_MessageNamesTheCode() {
        let error: Error = NewsError.unhandledStatusCode(401)

        XCTAssertEqual(error.localizedDescription, "Invalid Response StatusCode 401")
    }

    func test_Decode_MessageIncludesTheCause() {
        let cause = NSError(domain: "test", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing title"])
        let error: Error = NewsError.decode(error: cause)

        XCTAssertEqual(error.localizedDescription, "Decode Error Missing title")
    }
}
