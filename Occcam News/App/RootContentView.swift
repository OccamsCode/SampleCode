//
//  RootContentView.swift
//  Occcam News
//
//  Created by Brian Munjoma on 05/12/2023.
//

import SwiftUI

private enum RootTab {
    case headlines, search, saved
}

struct RootContentView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State var bookmarks = ArticleBookmarkObservable(PlistStore("bookmarks"))
    @AppStorage("menu_item_selection") var selectedMenuItem: MenuItem.ID?
    @State private var selection = RootTab.headlines // Tracks selected tab

    let repository: NewsRepository

    var body: some View {
        adaptiveContent
            .task { bookmarks.loadBookmarks() }
    }

    @ViewBuilder
    private var adaptiveContent: some View {
        switch horizontalSizeClass {
        case .regular:
            SideBarContentView(selectedMenuItem: $selectedMenuItem) {
                switch $0 {
                case .search:
                    searchView
                case .saved:
                    bookmarkView
                case .category(let newsCategory):
                    topHeadlinesView(newsCategory)
                }
            }
        default:
            TabView(selection: $selection) {
                headlinesTab
                searchTab
                bookmarkTab
            }
        }
    }
}

private extension RootContentView {
    private func topHeadlinesView(_ category: NewsCategory) -> some View {
        return NewsTabView(
            observable: ArticleListViewObservable(repository: repository, category: category),
            category: Binding { category } set: { selectedMenuItem = MenuItem.category($0).id }
        )
        .environment(bookmarks)
    }

    private var searchView: some View {
        return SearchTabView(observable:
            SearchObservable(repository: repository)
        )
        .environment(bookmarks)
    }

    private var bookmarkView: some View {
        return BookmarkTabView()
            .environment(bookmarks)
    }
}

private extension RootContentView {

    private var currentCategory: NewsCategory {
        switch MenuItem(selectedMenuItem) {
        case let .category(category):
            return category
        default:
            return .general
        }
    }

    private var headlinesTab: some View {
        return NavigationView {
            topHeadlinesView(currentCategory)
        }
        .tabItem {
            Image(systemName: selection == .headlines ? "newspaper.fill" : "newspaper")
            Text("News")
        }
        .tag(RootTab.headlines)
    }

    private var searchTab: some View {
        return NavigationView {
            searchView
        }
        .tabItem { Label("Search", systemImage: "magnifyingglass") }
        .tag(RootTab.search)
    }

    private var bookmarkTab: some View {
        return NavigationView {
            bookmarkView
        }
        .tabItem {  Label("Saved", systemImage: "bookmark") }
        .tag(RootTab.saved)
    }
}
