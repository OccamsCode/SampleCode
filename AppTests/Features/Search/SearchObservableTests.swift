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

    // MARK: - Search history

    func test_CreatingTheModel_LoadsNoHistory() async throws {
        let filename = try await makeHistoryFile(saved: ["one", "two"])

        let sut = SearchObservable(repository: ControlledRepository(), dataStore: PlistStore(filename))
        try await allowLateResponseToArrive()

        XCTAssertEqual(sut.searchHistoryTerms, [])
    }

    func test_LoadingHistoryAgain_DoesNotReadTheFileAgain() async throws {
        let filename = try await makeHistoryFile(saved: ["one", "two"])
        let sut = SearchObservable(repository: ControlledRepository(), dataStore: PlistStore(filename))
        sut.loadSearchHistory()
        try await waitUntil("saved terms are shown") { sut.searchHistoryTerms == ["one", "two"] }

        await PlistStore<[String]>(filename).save(["three"])
        sut.loadSearchHistory()
        try await allowLateResponseToArrive()

        XCTAssertEqual(sut.searchHistoryTerms, ["one", "two"])
    }

    func test_TermAddedBeforeHistoryLoads_KeepsSavedTerms() async throws {
        let filename = try await makeHistoryFile(saved: ["one", "two"])
        let sut = SearchObservable(repository: ControlledRepository(), dataStore: PlistStore(filename))

        sut.addHistory("new")

        let expected = ["new", "one", "two"]
        try await waitUntil("all terms are shown") { sut.searchHistoryTerms == expected }
        try await waitUntil("all terms are saved") { await PlistStore<[String]>(filename).load() == expected }
    }

    func test_TermAddedBeforeFullHistoryLoads_KeepsLimit() async throws {
        let filename = try await makeHistoryFile(saved: ["one", "two", "three"])
        let sut = SearchObservable(repository: ControlledRepository(),
                                   maximumSearchHistoryLimit: 3,
                                   dataStore: PlistStore(filename))

        sut.addHistory("new")

        let expected = ["new", "one", "two"]
        try await waitUntil("newest terms are shown") { sut.searchHistoryTerms == expected }
        try await waitUntil("newest terms are saved") { await PlistStore<[String]>(filename).load() == expected }
    }

    func test_SavedTermAddedAgainBeforeHistoryLoads_AppearsOnceAtTop() async throws {
        let filename = try await makeHistoryFile(saved: ["one", "Two"])
        let sut = SearchObservable(repository: ControlledRepository(), dataStore: PlistStore(filename))

        sut.addHistory("two")

        let expected = ["two", "one"]
        try await waitUntil("the term is shown once") { sut.searchHistoryTerms == expected }
        try await waitUntil("the term is saved once") { await PlistStore<[String]>(filename).load() == expected }
    }

    /// Saves `saved` to a new history file, which is deleted after the test
    private func makeHistoryFile(saved: [String]) async throws -> String {
        let filename = "SearchObservableTests-\(UUID().uuidString)"
        let fileURL = FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("\(filename).plist")
        addTeardownBlock { try? FileManager.default.removeItem(at: fileURL) }
        await PlistStore<[String]>(filename).save(saved)
        return filename
    }
}
