//
//  RepositoryThreadingTests.swift
//  AppTests
//

import XCTest
import os
@testable import Poppify
@testable import Occcam_News

/// Checks that decoding and mapping articles never run on the main thread, whatever the build settings.
@MainActor
final class RepositoryThreadingTests: XCTestCase {

    func test_FetchingHeadlinesFromTheMainActor_DecodesOffTheMainThread() async throws {
        let processor = ThreadRecordingProcessor()
        let sut = NewsRepository(client: MockClient(data: MockResponse.headlines), processor: processor)

        _ = try await sut.fetchTopHeadlines(inCategory: .general)

        XCTAssertEqual(processor.ranOnMainThread, false)
    }

    func test_SearchingFromTheMainActor_DecodesOffTheMainThread() async throws {
        let processor = ThreadRecordingProcessor()
        let sut = NewsRepository(client: MockClient(data: MockResponse.headlines), processor: processor)

        _ = try await sut.search(for: "Tesla")

        XCTAssertEqual(processor.ranOnMainThread, false)
    }
}

/// Decodes as the app does, and records whether it ran on the main thread.
private struct ThreadRecordingProcessor: ResponseProcessor {
    private let state = OSAllocatedUnfairLock<Bool?>(initialState: nil)

    var ranOnMainThread: Bool? { state.withLock { $0 } }

    func process<T: Decodable>(_ clientResponse: HTTPClientResponse, into type: T.Type) throws -> T {
        state.withLock { $0 = Thread.isMainThread }
        return try HeadlinesResponseProcessor().process(clientResponse, into: type)
    }
}
