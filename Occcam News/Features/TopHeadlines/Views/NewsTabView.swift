//
//  NewsTabView.swift
//  Occcam News
//
//  Created by Brian Munjoma on 21/11/2023.
//

import SwiftUI
import Poppify

struct NewsTabView: View {

    @State var observable: ArticleListViewObservable
    @Binding var category: NewsCategory

    var body: some View {
        AsyncContentView(source: observable, loadingView: LoadingView()) {
            Color.clear.onAppear { observable.load() }
        } content: { articles in
            ArticleListView(articles: articles)
                .navigationTitle(observable.selectedCategory.text)
                .navigationBarItems(trailing:
                    NavigationItemsView(selection: $category, buttonAction: observable.load)
                )
        }
        .onChange(of: category) { _, newCategory in
            observable.selectedCategory = newCategory
            observable.load()
        }
    }
}

extension NewsTabView {

    struct LoadingView: View {
        var body: some View {
            ArticleListView(articles: Array(repeating: .preview(), count: 4))
                .redacted(reason: .placeholder)
        }
    }
}

struct NewsTabView_Previews: PreviewProvider {

    struct PreviewRepo: TopHeadlinesRepository {
        func fetchTopHeadlines(inCategory: NewsCategory) async throws -> Result<[Article], RequestError> {
            return .failure(.invalidData)
        }
    }

    static var previews: some View {
        NewsTabView(observable: ArticleListViewObservable(repository: PreviewRepo(),
                                                          phase: .loading),
                    category: .constant(.general))
        .environment(ArticleBookmarkObservable(PreviewStore()))
            .previewDisplayName("Loading State")
        NewsTabView(observable: ArticleListViewObservable(repository: PreviewRepo(),
                                                          phase: .success([.preview()])),
                    category: .constant(.general))
            .previewDisplayName("Success State")
            .environment(ArticleBookmarkObservable(PreviewStore()))
        NewsTabView(observable: ArticleListViewObservable(repository: PreviewRepo(),
                                                          phase: .failure(RequestError.invalidData)),
                    category: .constant(.general))
            .previewDisplayName("Failed State")
            .environment(ArticleBookmarkObservable(PreviewStore()))
    }
}
