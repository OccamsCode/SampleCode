//
//  NewsRepository.swift
//  Occcam News
//
//  Created by Brian Munjoma on 17/11/2023.
//

import Foundation
import Injection
import Poppify

protocol TopHeadlinesRepository {
    func fetchTopHeadlines(inCategory: NewsCategory) async throws -> Result<[Article], RequestError>
}

protocol SearchNewsRepository {
    func search(for query: String) async throws -> Result<[Article], RequestError>
}

final class NewsRepository {
    @Injected(\.clientProvider) var client
    @Injected(\.responseProcessorProvider) var processor
}

extension NewsRepository: TopHeadlinesRepository {
    func fetchTopHeadlines(inCategory category: NewsCategory) async throws -> Result<[Article], RequestError> {
        let request = TopHeadlinesRequest(category)
        let response = try await client.asyncRequest(with: request)
        let processedObject = try processor.process(response, into: RemoteHeadlines.self)

        let (_, headlines) = DomainMapper.map(processedObject)
        return .success(headlines)
    }
}

extension NewsRepository: SearchNewsRepository {
    func search(for query: String) async throws -> Result<[Article], RequestError> {
        let request = SearchRequest(query)
        let response = try await client.asyncRequest(with: request)
        let processedObject = try processor.process(response, into: RemoteHeadlines.self)

        let (_, headlines) = DomainMapper.map(processedObject)
        return .success(headlines)
    }
}

protocol ResponseProcessor {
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
        guard statusCode == 200 else {
            throw RequestError.unhandledStatusCode(statusCode)
        }

        let data = clientResponse.data
        guard let decodedObject = try? JSONDecoder().decode(type.self, from: data) else {
            throw RequestError.invalidData
        }

        return decodedObject
    }
}
