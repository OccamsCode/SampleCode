//
//  Article.swift
//  Occcam News
//
//  Created by Brian Munjoma on 15/11/2023.
//

import Foundation

struct Article {
    let uuid: String
    let title: String
    let description: String
    let url: URL
    let image: URL?
    let publishedAt: Date
    let source: Source
}

extension Article: Identifiable {
    var id: String {
        return uuid
    }
}

extension Article: Equatable {}

extension Article: Codable {
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        title = try container.decode(String.self, forKey: .title)
        description = try container.decode(String.self, forKey: .description)
        url = try container.decode(URL.self, forKey: .url)
        image = try container.decodeIfPresent(URL.self, forKey: .image)
        publishedAt = try container.decode(Date.self, forKey: .publishedAt)
        source = try container.decode(Source.self, forKey: .source)
        // Bookmarks saved before articles had a uuid fall back to their URL
        uuid = try container.decodeIfPresent(String.self, forKey: .uuid) ?? url.absoluteString
    }
}

// swiftlint: disable line_length
extension Article: Previewable {
    static func preview() -> Article {
        return Article(
            uuid: UUID().uuidString,
            title: UUID().uuidString,
            description: "Know all about NISAR mission tests and the expected launch date from NASA NISAR Project Manager Phil Barela. It is a joint NASA and ISRO project.",
            url: URL(string: "https://bc.ctvnews.ca/b-c-to-test-emergency-alert-system-wednesday-1.6644970")!,
            image: nil,
            publishedAt: .distantPast,
            source: .preview()
        )
    }
}
// swiftlint: enable line_length
