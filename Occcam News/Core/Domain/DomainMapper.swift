//
//  DomainMapper.swift
//  Occcam News
//
//  Created by Brian Munjoma on 15/11/2023.
//

import Foundation

enum DomainMapper {
    static func map(_ remoteSource: RemoteSource) -> Source {
        // Since the iOS 17 SDK, URL(string:) percent-encodes invalid text instead of returning nil
        let url = URL(string: remoteSource.url).flatMap { $0.host == nil ? nil : $0 }
        return Source(name: remoteSource.name, url: url)
    }

    static func map(_ remoteArticle: RemoteArticle) -> Article {
        return Article(
            uuid: remoteArticle.id,
            title: remoteArticle.title,
            description: remoteArticle.description,
            url: remoteArticle.url,
            image: remoteArticle.image,
            // ISO 8601 parsing ignores the device's calendar, which DateFormatter does not
            publishedAt: (try? Date(remoteArticle.publishedAt, strategy: .iso8601)) ?? .now,
            source: map(remoteArticle.source)
        )
    }

    static func map(_ remoteHeadlines: RemoteHeadlines) -> (Int, [Article]) {
        return (remoteHeadlines.totalArticles, remoteHeadlines.articles.map {map($0)})
    }
}
