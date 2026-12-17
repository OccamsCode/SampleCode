//
//  TopHeadlinesRepositoryTests.swift
//  AppTests
//
//  Created by Brian Munjoma on 18/11/2023.
//

import XCTest
@testable import Poppify
@testable import Occcam_News

final class TopHeadlinesRepositoryTests: XCTestCase {

    func test_ClientThrowsError_RepositoryThrowsError() async {
        let sut = NewsRepository(client: MockClient(error: .err))

        do {
            _ = try await sut.fetchTopHeadlines(inCategory: .general)
            XCTFail("Expected an error to be thrown")
        } catch {
            guard case MockError.err = error else {
                return XCTFail("Unexpected error: \(error)")
            }
        }
    }

    func test_ClientReturnsUnauthorised_RepositoryThrowsStatusCode() async {
        let sut = NewsRepository(client: MockClient(statusCode: 401))

        do {
            _ = try await sut.fetchTopHeadlines(inCategory: .general)
            XCTFail("Expected an error to be thrown")
        } catch {
            guard case RequestError.unhandledStatusCode(401) = error else {
                return XCTFail("Unexpected error: \(error)")
            }
        }
    }

    func test_ClientReturnsInvalidData_RepositoryThrowsDecodeError() async {
        let sut = NewsRepository(client: MockClient(data: Data("invalid".utf8)))

        do {
            _ = try await sut.fetchTopHeadlines(inCategory: .general)
            XCTFail("Expected an error to be thrown")
        } catch {
            guard case RequestError.decode(error: is DecodingError) = error else {
                return XCTFail("Unexpected error: \(error)")
            }
        }
    }

    func test_ClientReturnsData_RepositoryReturnsData() async throws {
        let sut = NewsRepository(client: MockClient(data: MockResponse.headlines))

        guard case let .success(result) = try await sut.fetchTopHeadlines(inCategory: .general) else {
            return XCTFail("Success enum is not returned")
        }
        XCTAssertEqual(result.map(\.title), ["title"])
    }

    func test_ClientReturnsOtherSuccessStatus_RepositoryReturnsData() async throws {
        let sut = NewsRepository(client: MockClient(data: MockResponse.headlines, statusCode: 203))

        guard case let .success(result) = try await sut.fetchTopHeadlines(inCategory: .general) else {
            return XCTFail("Success enum is not returned")
        }
        XCTAssertEqual(result.count, 1)
    }
}
