//
//  CategoryChangeTests.swift
//  AppTests
//

import XCTest
import SwiftUI
@testable import Occcam_News

/// Shows the app's root view with a mocked client, and changes category the way the sidebar does.
@MainActor
final class CategoryChangeTests: XCTestCase {

    private let settingName = "menu_item_selection"
    private var savedSetting: String?
    private var window: UIWindow?

    override func setUp() async throws {
        savedSetting = UserDefaults.standard.string(forKey: settingName)
    }

    override func tearDown() async throws {
        window?.isHidden = true
        window = nil
        UserDefaults.standard.set(savedSetting, forKey: settingName)
    }

    func test_iPadLayout_QuickChanges_OnlyRequestTheLastCategory() async throws {
        try await assertQuickChangesOnlyRequestTheLastCategory(in: .regular)
    }

    func test_iPhoneLayout_QuickChanges_OnlyRequestTheLastCategory() async throws {
        try await assertQuickChangesOnlyRequestTheLastCategory(in: .compact)
    }

    private func assertQuickChangesOnlyRequestTheLastCategory(in sizeClass: UserInterfaceSizeClass,
                                                              file: StaticString = #filePath,
                                                              line: UInt = #line) async throws {
        let client = RateLimitedClient()
        let spacer = ControlledSpacer()
        choose(.general)
        try show(RootContentView(repository: NewsRepository(client: client, spacer: spacer)), in: sizeClass)
        try await waitUntil("general is requested", file: file, line: line) { await client.requested == ["general"] }

        await spacer.holdRequests()
        for (index, category) in [NewsCategory.sports, .science, .health].enumerated() {
            choose(category)
            try await waitUntil("\(category) asks for a turn", file: file, line: line) {
                await spacer.askedCount == index + 2
            }
        }
        await spacer.releaseRequests()
        try await waitUntil("a second request is sent", file: file, line: line) { await client.requested.count > 1 }

        try await allowLateResponseToArrive()

        let requested = await client.requested
        let askedCount = await spacer.askedCount
        XCTAssertEqual(requested, ["general", "health"], file: file, line: line)
        XCTAssertEqual(askedCount, 4, "One change asked for more than one request", file: file, line: line)
    }

    private func choose(_ category: NewsCategory) {
        UserDefaults.standard.set(category.id, forKey: settingName)
    }

    private func show(_ view: some View, in sizeClass: UserInterfaceSizeClass) throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: view.environment(\.horizontalSizeClass, sizeClass))
        window.makeKeyAndVisible()
        self.window = window
    }
}
