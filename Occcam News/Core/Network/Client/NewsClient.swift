//
//  NewsClient.swift
//  Occcam News
//
//  Created by Brian Munjoma on 17/11/2023.
//

import Foundation
import Poppify

/// Sends requests to the GNews API.
///
/// It stores only `Sendable` values, so it can be shared across tasks. Poppify's own types aren't
/// `Sendable` yet, so the environment is built from the key whenever it's needed.
struct NewsClient: AsyncHTTPClient, Sendable {
    private let apiKey: String
    private let session: any AsyncURLSessionType & Sendable

    init(apiKey: String, session: any AsyncURLSessionType & Sendable = URLSession.shared) {
        self.apiKey = apiKey
        self.session = session
    }

    var environment: EnvironmentType {
        EnvironmentInfo(scheme: .secure,
                        endpoint: "gnews.io",
                        additionalHeaders: [:],
                        secret: .queryItem(URLQueryItem(name: "apikey", value: apiKey)))
    }

    var urlSession: AsyncURLSessionType { session }
}

extension NewsClient {
    /// A client using the API key from the app's Info.plist, which comes from Secrets.xcconfig.
    static func fromInfoPlist(_ bundle: Bundle = .main) -> NewsClient {
        guard let key = bundle.infoDictionary?["SECRET_KEY"] as? String, !key.isEmpty else {
            fatalError("App Key not supplied")
        }
        return NewsClient(apiKey: key)
    }
}
