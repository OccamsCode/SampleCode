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

    var sut: TopHeadlinesRepository!
    private var client: MockClient!

    override func setUp() {
        client = MockClient()
        let repo = NewsRepository()
        repo.client = client
        sut = repo
    }

    override func tearDown() {
        client = nil
        sut = nil
    }

    func test_ClientThrowsError_RepositoryThrowsError() async {

        client.error = MockError.err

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

        client.statusCode = 401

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

        client.data = Data("invalid".utf8)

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

        client.data = MockResponse.headlines

        guard case let .success(result) = try await sut.fetchTopHeadlines(inCategory: .general) else {
            return XCTFail("Success enum is not returned")
        }
        XCTAssertEqual(result.map(\.title), ["title"])
    }

    func test_ClientReturnsOtherSuccessStatus_RepositoryReturnsData() async throws {

        client.statusCode = 203
        client.data = MockResponse.headlines

        guard case let .success(result) = try await sut.fetchTopHeadlines(inCategory: .general) else {
            return XCTFail("Success enum is not returned")
        }
        XCTAssertEqual(result.count, 1)
    }
}
