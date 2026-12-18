//
//  NewsError.swift
//  Occcam News
//

import Foundation

/// A response arrived, but the app can't use it.
enum NewsError: Error {
    /// The status code wasn't in the 2xx range.
    case unhandledStatusCode(Int)

    /// The data couldn't be decoded, for the given reason.
    case decode(error: Error)
}

extension NewsError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .unhandledStatusCode(let code): "Invalid Response StatusCode \(code)"
        case .decode(let error): "Decode Error \(error.localizedDescription)"
        }
    }
}
