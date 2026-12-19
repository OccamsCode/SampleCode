//
//  ArticleListViewObservable.swift
//  Occcam News
//
//  Created by Brian Munjoma on 20/11/2023.
//

import Observation

@MainActor
@Observable
final class ArticleListViewObservable: LoadableObject {

    private let repository: TopHeadlinesRepository
    private var loadTask: Task<Void, Never>?
    private(set) var phase: LoadingState<[Article]>
    var selectedCategory: NewsCategory

    internal init(repository: TopHeadlinesRepository,
                  phase: LoadingState<[Article]> = .idle,
                  category: NewsCategory = .general) {
        self.repository = repository
        self.phase = phase
        self.selectedCategory = category
    }

    func fetchArticles() async {

        if Task.isCancelled { return }
        phase = .loading

        do {
            let result = try await repository.fetchTopHeadlines(inCategory: selectedCategory)
            if Task.isCancelled { return }
            switch result {
            case .success(let articles):
                phase = .success(articles)
            case .failure(let failure):
                phase = .failure(failure)
            }
        } catch {
            if Task.isCancelled { return }
            phase = .failure(error)
        }
    }

    /// Cancels any earlier load, so an older response can't replace a newer one
    func load() {
        loadTask?.cancel()
        loadTask = Task {
            await fetchArticles()
        }
    }
}
