//
//  OCNApp.swift
//  Occcam News
//
//  Created by Brian Munjoma on 13/11/2023.
//

import SwiftUI

@main
struct OCNApp: App {
    private let repository = NewsRepository(client: NewsClient.fromInfoPlist())

    var body: some Scene {
        WindowGroup {
            RootContentView(repository: repository)
        }
    }
}
