//
//  SearchObservable.swift
//  Occcam News
//
//  Created by Brian Munjoma on 30/11/2023.
//

import Foundation

@MainActor
class SearchObservable: ObservableObject, LoadableObject {

    private let repository: SearchNewsRepository
    private var loadTask: Task<Void, Never>?
    private let dataStore: PlistStore<[String]>
    private var storeTask: Task<Void, Never>?
    @Published private(set) var phase: LoadingState<[Article]>
    @Published var searchTerm: String
    @Published var searchHistoryTerms: [String]

    private let maximumSearchHistoryLimit: Int
    private let needsSavedHistory: Bool

    internal init(repository: SearchNewsRepository,
                  phase: LoadingState<[Article]> = .idle,
                  searchTerm: String = "",
                  searchHistoryItems: [String] = [],
                  maximumSearchHistoryLimit: Int = 10,
                  dataStore: PlistStore<[String]> = PlistStore("SearchHistory")) {
        self.repository = repository
        self.dataStore = dataStore
        self.phase = phase
        self.searchTerm = searchTerm
        self.searchHistoryTerms = searchHistoryItems
        self.maximumSearchHistoryLimit = maximumSearchHistoryLimit
        self.needsSavedHistory = searchHistoryItems.isEmpty
    }

    private var searchQuery: String {
        searchTerm.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func searchArticles() async {

        if Task.isCancelled { return }
        let searchQuery = searchQuery
        if searchQuery.isEmpty { return }
        phase = .loading
        do {
            let result = try await repository.search(for: searchQuery)
            if Task.isCancelled { return }
            switch result {
            case .success(let success):
                phase = .success(success)
            case .failure(let failure):
                phase = .failure(failure)
            }
        } catch {
            if Task.isCancelled { return }
            phase = .failure(error)
        }
    }

    /// Cancels any earlier search, so an older response can't replace a newer one
    func load() {
        // A blank search does nothing, so let the current one finish
        if searchQuery.isEmpty { return }
        loadTask?.cancel()
        loadTask = Task {
            await searchArticles()
        }
    }

    func resetToIdle() {
        loadTask?.cancel()
        phase = .idle
    }

    func addHistory(_ newSearchTerm: String) {
        if let index = searchHistoryTerms.firstIndex(where: {
            newSearchTerm.caseInsensitiveCompare($0) == .orderedSame
        }) {
            searchHistoryTerms.remove(at: index)
        } else if searchHistoryTerms.count == maximumSearchHistoryLimit {
            searchHistoryTerms.removeLast()
        }

        searchHistoryTerms.insert(newSearchTerm, at: searchHistoryTerms.startIndex)
        persistSearchHistory()
    }

    func removeHistory(_ newSearchTerm: String) {
        searchHistoryTerms.removeAll {
            newSearchTerm.caseInsensitiveCompare($0) == .orderedSame
        }
        persistSearchHistory()
    }

    func clearAllHistory() {
        searchHistoryTerms.removeAll()
        persistSearchHistory()
    }

    /// Reads the saved terms the first time it's called, unless the model was created with some.
    func loadSearchHistory() {
        guard needsSavedHistory, storeTask == nil else { return }
        storeTask = Task {
            let savedTerms = await dataStore.load() ?? []
            // Keep any terms added while the saved ones were loading, newest first
            let olderTerms = savedTerms.filter { savedTerm in
                !searchHistoryTerms.contains { savedTerm.caseInsensitiveCompare($0) == .orderedSame }
            }
            searchHistoryTerms = Array((searchHistoryTerms + olderTerms).prefix(maximumSearchHistoryLimit))
        }
    }

    /// Waits for the load and any earlier saves, so saved terms are never overwritten by a partial list
    private func persistSearchHistory() {
        loadSearchHistory()
        storeTask = Task { [previousTask = storeTask] in
            await previousTask?.value
            await dataStore.save(searchHistoryTerms)
        }
    }
}
