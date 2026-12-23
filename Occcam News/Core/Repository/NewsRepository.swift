//
//  NewsRepository.swift
//  Occcam News
//
//  Created by Brian Munjoma on 17/11/2023.
//

import Foundation
import Poppify

protocol TopHeadlinesRepository: Sendable {
    func fetchTopHeadlines(inCategory: NewsCategory) async throws -> Result<[Article], RequestError>
}

protocol SearchNewsRepository: Sendable {
    func search(for query: String) async throws -> Result<[Article], RequestError>
}

struct NewsRepository {
    private let client: any AsyncHTTPClient & Sendable
    private let processor: any ResponseProcessor
    private let spacer: any RequestSpacing

    init(client: any AsyncHTTPClient & Sendable,
         processor: any ResponseProcessor = HeadlinesResponseProcessor(),
         spacer: any RequestSpacing = RequestSpacer()) {
        self.client = client
        self.processor = processor
        self.spacer = spacer
    }
}

extension NewsRepository: TopHeadlinesRepository {
    /// Runs in the background, so decoding and mapping never block the main thread.
    @concurrent func fetchTopHeadlines(
        inCategory category: NewsCategory
    ) async throws -> Result<[Article], RequestError> {
        let request = TopHeadlinesRequest(category)
        try await spacer.waitForTurn()
        let response = try await client.asyncRequest(with: request)
        let processedObject = try processor.process(response, into: RemoteHeadlines.self)

        let (_, headlines) = DomainMapper.map(processedObject)
        return .success(headlines)
    }
}

extension NewsRepository: SearchNewsRepository {
    /// Runs in the background, so decoding and mapping never block the main thread.
    @concurrent func search(for query: String) async throws -> Result<[Article], RequestError> {
        let request = SearchRequest(query)
        try await spacer.waitForTurn()
        let response = try await client.asyncRequest(with: request)
        let processedObject = try processor.process(response, into: RemoteHeadlines.self)

        let (_, headlines) = DomainMapper.map(processedObject)
        return .success(headlines)
    }
}

protocol ResponseProcessor: Sendable {
    func process<T>(
        _ clientResponse: HTTPClientResponse,
        into type: T.Type
    ) throws -> T where T: Decodable
}

struct HeadlinesResponseProcessor: ResponseProcessor {
    func process<T>(
        _ clientResponse: HTTPClientResponse,
        into type: T.Type
    ) throws -> T where T: Decodable {
        let statusCode = clientResponse.httpURLResponse.statusCode
        guard (200...299).contains(statusCode) else {
            throw NewsError.unhandledStatusCode(statusCode)
        }

        do {
            return try JSONDecoder().decode(type, from: clientResponse.data)
        } catch {
            throw NewsError.decode(error: error)
        }
    }
}
