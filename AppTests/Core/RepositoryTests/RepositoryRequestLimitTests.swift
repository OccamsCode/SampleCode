//
//  RepositoryRequestLimitTests.swift
//  AppTests
//

import XCTest
@testable import Occcam_News

/// Checks that the app keeps to GNews's limit of one request per second.
final class RepositoryRequestLimitTests: XCTestCase {

    func test_HeadlinesThenSearchStraightAway_AreBothAccepted() async throws {
        let client = RateLimitedClient()
        let sut = NewsRepository(client: client)

        async let headlines = sut.fetchTopHeadlines(inCategory: .general)
        async let search = sut.search(for: "Tesla")
        _ = try await (headlines, search)

        let rejectedCount = await client.rejectedCount
        XCTAssertEqual(rejectedCount, 0)
    }

    func test_RequestCancelledWhileWaiting_IsNotSentOrWaitedFor() async throws {
        let client = RateLimitedClient()
        let sut = NewsRepository(client: client)
        let start = ContinuousClock.now

        _ = try await sut.fetchTopHeadlines(inCategory: .general)
        let skipped = Task { try await sut.fetchTopHeadlines(inCategory: .sports) }
        try await Task.sleep(for: .milliseconds(100))
        skipped.cancel()
        _ = await skipped.result
        _ = try await sut.fetchTopHeadlines(inCategory: .health)

        let requested = await client.requested
        XCTAssertEqual(requested, ["general", "health"])
        XCTAssertLessThan(ContinuousClock.now - start, .seconds(2), "The cancelled request used up a turn")
    }
}
