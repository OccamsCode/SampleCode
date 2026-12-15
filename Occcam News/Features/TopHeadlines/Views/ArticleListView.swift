//
//  ArticleListView.swift
//  AppTests
//
//  Created by Brian Munjoma on 15/11/2023.
//

import SwiftUI

struct ArticleListView: View {

    let articles: [Article]
    @State private var selectedArticle: Article?
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private var regularHorizontalSizeClass: Bool {
        return horizontalSizeClass == .regular
    }

    var body: some View {
        AdaptiveLayoutContentView {
            ForEach(articles) { article in
                ArticleRowView(article: article)
                    .onTapGesture {
                        selectedArticle = article
                    }
                    .frame(height: regularHorizontalSizeClass ? 360 : nil)
                    .background( regularHorizontalSizeClass ? Color(uiColor: .systemBackground) : .clear)
                    .mask(RoundedRectangle(cornerRadius: regularHorizontalSizeClass ? 8 : 0))
                    .shadow(radius: regularHorizontalSizeClass ? 4 : 0)
                    .padding(.bottom, regularHorizontalSizeClass ? 4 : 0)
            }
        }
        .sheet(item: $selectedArticle) { article in
            SafariView(url: article.url)
                .edgesIgnoringSafeArea(.bottom)
        }
    }
}

struct ArticleListView_Previews: PreviewProvider {

    static var previews: some View {
        ArticleListView(articles: Array(repeating: .preview(), count: 4))
            .environmentObject(ArticleBookmarkObservable(PreviewStore()))
    }
}
