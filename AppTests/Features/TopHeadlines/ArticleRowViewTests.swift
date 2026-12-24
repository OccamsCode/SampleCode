//
//  ArticleRowViewTests.swift
//  AppTests
//
//  Created by Brian Munjoma on 24/12/2026.
//

import SwiftUI
import XCTest
@testable import Occcam_News

@MainActor
final class ArticleRowViewTests: XCTestCase {

    private let availableSize = CGSize(width: 390, height: 360)

    func test_CompactWidth_VeryWideImage_RowFitsAvailableWidth() async throws {
        let width = try await widthOfRowShowingVeryWideImage(horizontalSizeClass: .compact)

        XCTAssertEqual(width, 390)
    }

    func test_RegularWidth_VeryWideImage_RowFitsAvailableWidth() async throws {
        let width = try await widthOfRowShowingVeryWideImage(horizontalSizeClass: .regular)

        XCTAssertEqual(width, 390)
    }

    // MARK: - Helpers
    private func widthOfRowShowingVeryWideImage(horizontalSizeClass: UserInterfaceSizeClass) async throws -> CGFloat {
        let imageURL = try makeRedImage(size: CGSize(width: 3000, height: 300))
        let row = ArticleRowView(article: makeArticle(image: imageURL))
            .environment(ArticleBookmarkObservable(PreviewStore()))
            .environment(\.horizontalSizeClass, horizontalSizeClass)
        let controller = UIHostingController(rootView: row)
        let window = UIWindow(frame: CGRect(origin: .zero, size: availableSize))
        window.rootViewController = controller
        window.isHidden = false
        defer { window.isHidden = true }

        // The image loads in the background, and the row is only too wide once it's showing
        let deadline = ContinuousClock.now + .seconds(60)
        while !isRedShowing(in: controller.view) {
            guard ContinuousClock.now < deadline else {
                throw XCTestError(.timeoutWhileWaiting)
            }
            try await Task.sleep(for: .milliseconds(50))
        }
        return controller.sizeThatFits(in: availableSize).width
    }

    private func makeRedImage(size: CGSize) throws -> URL {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let data = UIGraphicsImageRenderer(size: size, format: format).pngData { context in
            UIColor.red.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
        let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString).png")
        try data.write(to: url)
        addTeardownBlock { try FileManager.default.removeItem(at: url) }
        return url
    }

    /// Looks at one pixel, in the middle of the row's image
    private func isRedShowing(in view: UIView) -> Bool {
        var pixel: [UInt8] = [0, 0, 0, 0]
        let snapshot = UIGraphicsImageRenderer(bounds: view.bounds).image { _ in
            view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
        }
        guard let image = snapshot.cgImage,
              let context = CGContext(data: &pixel, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let middle = image.cropping(to: CGRect(x: image.width / 2, y: image.height / 4, width: 1, height: 1))
        else { return false }
        context.draw(middle, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        return pixel[0] > 200 && pixel[1] < 80 && pixel[2] < 80
    }

    private func makeArticle(image: URL) -> Article {
        Article(uuid: "1",
                title: "title",
                description: "description",
                url: URL(string: "https://www.example.com/article")!,
                image: image,
                publishedAt: .distantPast,
                source: Source(name: "name", url: URL(string: "https://www.example.com")!))
    }
}
