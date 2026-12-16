//
//  SearchObservableTests.swift
//  AppTests
//

import XCTest
@testable import Occcam_News

@MainActor
final class SearchObservableTests: XCTestCase {

    private func makeSUT(_ repository: ControlledRepository, searchTerm: String) -> SearchObservable {
        // Passing history stops the search history file from being read
        SearchObservable(repository: repository, searchTerm: searchTerm, searchHistoryItems: ["history"])
    }

    func test_OlderSearchArrivingLast_IsIgnored() async throws {
        let repository = ControlledRepository()
        let sut = makeSUT(repository, searchTerm: "first")

        sut.load()
        try await waitUntil("first is requested") { await repository.hasRequest(for: "first") }
        sut.searchTerm = "second"
        sut.load()
        try await waitUntil("second is requested") { await repository.hasRequest(for: "second") }

        await repository.respond(to: "second", with: [.stub("second")])
        try await waitUntil("second is shown") { sut.phase.articleIDs == ["second"] }
        await repository.respond(to: "first", with: [.stub("first")])
        try await allowLateResponseToArrive()

        XCTAssertEqual(sut.phase.articleIDs, ["second"])
    }

    func test_ResponseArrivingAfterSearchIsCleared_IsIgnored() async throws {
        let repository = ControlledRepository()
        let sut = makeSUT(repository, searchTerm: "first")

        sut.load()
        try await waitUntil("first is requested") { await repository.hasRequest(for: "first") }
        sut.searchTerm = ""
        sut.resetToIdle()
        await repository.respond(to: "first", with: [.stub("first")])
        try await allowLateResponseToArrive()

        guard case .idle = sut.phase else { return XCTFail("Expected idle, got \(sut.phase)") }
    }

    func test_BlankSearch_LeavesCurrentSearchRunning() async throws {
        let repository = ControlledRepository()
        let sut = makeSUT(repository, searchTerm: "first")

        sut.load()
        try await waitUntil("first is requested") { await repository.hasRequest(for: "first") }
        sut.searchTerm = "   "
        sut.load()
        await repository.respond(to: "first", with: [.stub("first")])

        try await waitUntil("first is shown") { sut.phase.articleIDs == ["first"] }
    }
}
