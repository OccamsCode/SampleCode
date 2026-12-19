//
//  ArticleBookmarkObservable.swift
//  Occcam News
//
//  Created by Brian Munjoma on 23/11/2023.
//

import SwiftUI

@MainActor
class ArticleBookmarkObservable<LocalStore: Store>: ObservableObject where LocalStore.Value == [Article] {
    @Published private(set) var bookmarks: [Article] = []
    private let store: LocalStore
    private var storeTask: Task<Void, Never>?

    init(_ store: LocalStore) {
        self.store = store
    }

    /// Reads the saved bookmarks the first time it's called, and does nothing after that.
    func loadBookmarks() {
        guard storeTask == nil else { return }
        storeTask = Task {
            let savedBookmarks = await store.load() ?? []
            // Keep any bookmarks added while the saved ones were loading
            bookmarks += savedBookmarks.filter { !isBookmarked(for: $0) }
        }
    }

    func isBookmarked(for article: Article) -> Bool {
        bookmarks.contains { isSameArticle($0, article) }
    }

    func addBookmark(for article: Article) {
        guard !isBookmarked(for: article) else { return }
        bookmarks.insert(article, at: 0)
        persistBookmarks()
    }

    @discardableResult
    func removeBookmark(for article: Article) -> Article? {
        guard let index = bookmarks.firstIndex(where: { isSameArticle($0, article) }) else { return nil }
        let removedArticle = bookmarks.remove(at: index)
        persistBookmarks()
        return removedArticle
    }

    // Bookmarks saved before articles had a uuid can only be matched by URL
    private func isSameArticle(_ lhs: Article, _ rhs: Article) -> Bool {
        lhs.id == rhs.id || lhs.url == rhs.url
    }

    /// Waits for the load and any earlier saves, so saved bookmarks are never overwritten by a partial list
    private func persistBookmarks() {
        loadBookmarks()
        storeTask = Task { [previousTask = storeTask] in
            await previousTask?.value
            await store.save(bookmarks)
        }
    }
}
