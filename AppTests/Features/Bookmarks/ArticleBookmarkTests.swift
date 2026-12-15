//
//  ArticleBookmarkTests.swift
//  AppTests
//
//  Created by Brian Munjoma on 15/12/2026.
//

import XCTest
@testable import Occcam_News

final class ArticleBookmarkTests: XCTestCase {

    private let url = URL(string: "https://www.example.com/article")!

    // MARK: - Decoding
    func test_DecodingBookmarkWithoutUUID_UsesURLAsID() throws {
        let data = try PropertyListEncoder().encode([LegacyArticle(url: url)])

        let result = try PropertyListDecoder().decode([Article].self, from: data)

        XCTAssertEqual(result.map(\.id), [url.absoluteString])
        XCTAssertEqual(result.first?.title, "title")
    }

    func test_DecodingBookmarkWithUUID_KeepsUUID() throws {
        let article = makeArticle(uuid: "1")
        let data = try PropertyListEncoder().encode([article])

        let result = try PropertyListDecoder().decode([Article].self, from: data)

        XCTAssertEqual(result, [article])
    }

    // MARK: - Matching
    @MainActor
    func test_BookmarkSavedWithoutUUID_MatchesFetchedArticle() {
        let sut = ArticleBookmarkObservable(PreviewStore())
        let saved = makeArticle(uuid: url.absoluteString)
        let fetched = makeArticle(uuid: "1")

        sut.addBookmark(for: saved)
        XCTAssertTrue(sut.isBookmarked(for: fetched))

        sut.addBookmark(for: fetched)
        XCTAssertEqual(sut.bookmarks, [saved])

        sut.removeBookmark(for: fetched)
        XCTAssertTrue(sut.bookmarks.isEmpty)
    }

    @MainActor
    func test_ArticlesWithSameTitle_AreSeparateBookmarks() {
        let sut = ArticleBookmarkObservable(PreviewStore())
        let other = makeArticle(uuid: "2", url: URL(string: "https://www.example.com/other")!)

        sut.addBookmark(for: makeArticle(uuid: "1"))

        XCTAssertFalse(sut.isBookmarked(for: other))
    }

    private func makeArticle(uuid: String, url: URL? = nil) -> Article {
        Article(uuid: uuid,
                title: "title",
                description: "description",
                url: url ?? self.url,
                image: nil,
                publishedAt: .distantPast,
                source: Source(name: "name", url: nil))
    }
}

/// The shape of bookmarks saved before articles had a `uuid`
private struct LegacyArticle: Encodable {
    var title = "title"
    var description = "description"
    let url: URL
    var publishedAt = Date.distantPast
    var source = Source(name: "name", url: nil)
}
