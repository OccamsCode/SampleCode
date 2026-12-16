//
//  ArticleListViewObservableTests.swift
//  AppTests
//

import XCTest
@testable import Occcam_News

@MainActor
final class ArticleListViewObservableTests: XCTestCase {

    func test_OlderResponseArrivingLast_IsIgnored() async throws {
        let repository = ControlledRepository()
        let sut = ArticleListViewObservable(repository: repository, category: .general)

        sut.load()
        try await waitUntil("general is requested") { await repository.hasRequest(for: "general") }
        sut.selectedCategory = .sports
        sut.load()
        try await waitUntil("sports is requested") { await repository.hasRequest(for: "sports") }

        await repository.respond(to: "sports", with: [.stub("sports")])
        try await waitUntil("sports is shown") { sut.phase.articleIDs == ["sports"] }
        await repository.respond(to: "general", with: [.stub("general")])
        try await allowLateResponseToArrive()

        XCTAssertEqual(sut.phase.articleIDs, ["sports"])
    }

    func test_OlderResponseArrivingFirst_IsIgnored() async throws {
        let repository = ControlledRepository()
        let sut = ArticleListViewObservable(repository: repository, category: .general)

        sut.load()
        try await waitUntil("general is requested") { await repository.hasRequest(for: "general") }
        sut.selectedCategory = .sports
        sut.load()
        try await waitUntil("sports is requested") { await repository.hasRequest(for: "sports") }

        await repository.respond(to: "general", with: [.stub("general")])
        try await allowLateResponseToArrive()
        XCTAssertNil(sut.phase.articleIDs)

        await repository.respond(to: "sports", with: [.stub("sports")])
        try await waitUntil("sports is shown") { sut.phase.articleIDs == ["sports"] }
    }
}
