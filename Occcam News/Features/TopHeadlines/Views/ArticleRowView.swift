//
//  ArticleRowView.swift
//  AppTests
//
//  Created by Brian Munjoma on 15/11/2023.
//

import SwiftUI

@MainActor
struct ArticleRowView {
    // MARK: Environment
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    // MARK: Private Properties
    // Shared by every row, because creating a formatter is expensive
    private static let relativeDateFormatter = RelativeDateTimeFormatter()

    // MARK: Public Properties
    let article: Article

    // MARK: Computed Properties
    private var articleInformationText: String {
        let relativeTime = Self.relativeDateFormatter.localizedString(for: article.publishedAt, relativeTo: .now)
        return "\(article.source.name) · \(relativeTime)"
    }
}

// MARK: - View
extension ArticleRowView: View {
    // MARK: Body
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ArticleImageView(url: article.image)

            VStack(alignment: .leading, spacing: 8) {
                Text(article.title)
                    .font(.headline)
                    .lineLimit(3)
                Text(article.description)
                    .font(.subheadline)
                    .lineLimit(2)

                if horizontalSizeClass == .regular {
                    Spacer()
                }

                HStack {
                    Text(articleInformationText)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                    Spacer()
                    BookmarkButton(article: article)
                    ShareButton(url: article.url)
                }
            }
            .padding([.horizontal, .bottom])
        }
    }
}

// MARK: - Image
@MainActor
private struct ArticleImageView {
    // MARK: Environment
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    // MARK: Public Properties
    let url: URL?

    // MARK: Computed Properties
    private var isRegularWidth: Bool { horizontalSizeClass == .regular }
}

extension ArticleImageView: View {
    // MARK: Body
    var body: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .empty:
                ProgressView()
            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()
            case .failure:
                Image(systemName: "photo")
                    .imageScale(.large)
            @unknown default:
                fatalError()
            }
        }
        // Without a minimum width, a very wide image makes the whole row wider than the screen
        .frame(minWidth: 0,
               maxWidth: .infinity,
               minHeight: isRegularWidth ? nil : 200,
               idealHeight: isRegularWidth ? 200 : nil,
               maxHeight: isRegularWidth ? 250 : 300)
        .background(Color.gray.opacity(0.3))
        .clipped()
    }
}

// MARK: - Bookmark Button
// Observes the bookmarks here, so a change updates only the buttons and not whole rows
@MainActor
private struct BookmarkButton {
    // MARK: Environment
    @Environment(ArticleBookmarkObservable.self) private var bookmarks

    // MARK: Public Properties
    let article: Article

    // MARK: Functions
    private func toggleBookmark() {
        if bookmarks.isBookmarked(for: article) {
            bookmarks.removeBookmark(for: article)
        } else {
            bookmarks.addBookmark(for: article)
        }
    }
}

extension BookmarkButton: View {
    // MARK: Body
    var body: some View {
        Button(action: toggleBookmark) {
            Image(systemName: bookmarks.isBookmarked(for: article) ? "bookmark.fill" : "bookmark")
        }
        .buttonStyle(.bordered)
    }
}

// MARK: - Share Button
@MainActor
private struct ShareButton {
    // MARK: Public Properties
    let url: URL

    // MARK: @State
    @State private var isSharing = false
}

extension ShareButton: View {
    // MARK: Body
    var body: some View {
        Button { isSharing = true } label: {
            Image(systemName: "square.and.arrow.up")
        }
        .buttonStyle(.bordered)
        .sheet(isPresented: $isSharing) {
            ShareView(activityItems: [url])
                .edgesIgnoringSafeArea(.bottom)
        }
    }
}

#Preview {
    ArticleRowView(article: .preview())
        .environment(ArticleBookmarkObservable(PlistStore<[Article]>("preview-bookmarks")))
}
