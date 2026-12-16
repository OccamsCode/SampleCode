//
//  ControlledRepository.swift
//  AppTests
//

import XCTest
import Poppify
@testable import Occcam_News

/// Holds every request until the test answers it, so a test can choose the order responses arrive in.
/// Like a slow server, it still answers requests that have been cancelled.
actor ControlledRepository: TopHeadlinesRepository, SearchNewsRepository {

    private var requests: [String: CheckedContinuation<[Article], Never>] = [:]

    func fetchTopHeadlines(inCategory category: NewsCategory) async throws -> Result<[Article], RequestError> {
        .success(await response(for: category.rawValue))
    }

    func search(for query: String) async throws -> Result<[Article], RequestError> {
        .success(await response(for: query))
    }

    func hasRequest(for key: String) -> Bool {
        requests[key] != nil
    }

    func respond(to key: String, with articles: [Article]) {
        requests.removeValue(forKey: key)?.resume(returning: articles)
    }

    private func response(for key: String) async -> [Article] {
        await withCheckedContinuation { requests[key] = $0 }
    }
}

extension XCTestCase {

    /// Waits for a condition to become true, and fails the test if it doesn't within two seconds.
    @MainActor
    func waitUntil(_ message: String,
                   file: StaticString = #filePath,
                   line: UInt = #line,
                   _ condition: @MainActor () async -> Bool) async throws {
        for _ in 0..<200 {
            if await condition() { return }
            try await Task.sleep(nanoseconds: 10_000_000)
        }
        XCTFail("Timed out waiting: \(message)", file: file, line: line)
    }

    /// Gives a late response time to be handled, for checking that it changed nothing.
    @MainActor
    func allowLateResponseToArrive() async throws {
        try await Task.sleep(nanoseconds: 100_000_000)
    }
}

extension LoadingState where T == [Article] {
    var articleIDs: [String]? {
        guard case .success(let articles) = self else { return nil }
        return articles.map(\.id)
    }
}

extension Article {
    static func stub(_ id: String) -> Article {
        Article(uuid: id,
                title: id,
                description: "description",
                url: URL(string: "https://www.example.com/\(id)")!,
                image: nil,
                publishedAt: .distantPast,
                source: Source(name: "name", url: nil))
    }
}
