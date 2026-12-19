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

    // MARK: - Saving
    func test_RemovingBookmarkAddedSinceLoading_IsSaved() async throws {
        let filename = "ArticleBookmarkTests-\(UUID().uuidString)"
        let fileURL = FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("\(filename).plist")
        addTeardownBlock { try? FileManager.default.removeItem(at: fileURL) }
        let original = [makeArticle(uuid: "1")]
        let added = makeArticle(uuid: "2", url: URL(string: "https://www.example.com/other")!)
        await PlistStore<[Article]>(filename).save(original)

        let sut = PlistStore<[Article]>(filename)
        _ = await sut.load()
        await sut.save([added] + original)
        await sut.save(original)

        let reopened = await PlistStore<[Article]>(filename).load()
        XCTAssertEqual(reopened, original)
    }

    // MARK: - Loading

    @MainActor
    func test_CreatingTheModel_LoadsNothing() async throws {
        let filename = try await makeBookmarksFile(saved: [.stub("1"), .stub("2")])

        let sut = ArticleBookmarkObservable(PlistStore<[Article]>(filename))
        try await allowLateResponseToArrive()

        XCTAssertEqual(sut.bookmarks, [])
    }

    @MainActor
    func test_LoadingAgain_DoesNotReadTheFileAgain() async throws {
        let filename = try await makeBookmarksFile(saved: [.stub("1"), .stub("2")])
        let sut = ArticleBookmarkObservable(PlistStore<[Article]>(filename))
        sut.loadBookmarks()
        try await waitUntil("saved bookmarks are shown") { sut.bookmarks == [.stub("1"), .stub("2")] }

        await PlistStore<[Article]>(filename).save([.stub("3")])
        sut.loadBookmarks()
        try await allowLateResponseToArrive()

        XCTAssertEqual(sut.bookmarks, [.stub("1"), .stub("2")])
    }

    @MainActor
    func test_BookmarkAddedBeforeLoadingFinishes_KeepsSavedBookmarks() async throws {
        let filename = "ArticleBookmarkTests-\(UUID().uuidString)"
        let fileURL = FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("\(filename).plist")
        addTeardownBlock { try? FileManager.default.removeItem(at: fileURL) }
        await PlistStore<[Article]>(filename).save([.stub("1"), .stub("2")])

        let sut = ArticleBookmarkObservable(PlistStore<[Article]>(filename))
        sut.addBookmark(for: .stub("new"))

        let expected: [Article] = [.stub("new"), .stub("1"), .stub("2")]
        try await waitUntil("all bookmarks are shown") { sut.bookmarks == expected }
        try await waitUntil("all bookmarks are saved") {
            await PlistStore<[Article]>(filename).load() == expected
        }
    }

    /// Saves `saved` to a new bookmarks file, which is deleted after the test
    private func makeBookmarksFile(saved: [Article]) async throws -> String {
        let filename = "ArticleBookmarkTests-\(UUID().uuidString)"
        let fileURL = FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("\(filename).plist")
        addTeardownBlock { try? FileManager.default.removeItem(at: fileURL) }
        await PlistStore<[Article]>(filename).save(saved)
        return filename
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
