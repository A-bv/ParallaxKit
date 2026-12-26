import SwiftUI
import XCTest
@testable import ParallaxKit

@MainActor
final class ParallaxCarouselLayoutTests: XCTestCase {
    private struct Item: Identifiable {
        let id: Int
    }

    private let items = (0..<4).map(Item.init)

    func testCarouselTakesItsDefaultHeightInAVerticalScrollView() {
        let recorder = FrameRecorder()
        _ = HostedView(
            ScrollView {
                ParallaxCarousel(items) { _ in
                    Color.orange
                }
                .recordFrame("carousel", in: recorder)
            }
        )

        XCTAssertEqual(recorder.frame(of: "carousel").height, 260, accuracy: 0.5)
    }

    func testCarouselKeepsTheHeightItIsGiven() {
        let recorder = FrameRecorder()
        _ = HostedView(
            ScrollView {
                ParallaxCarousel(items) { _ in
                    Color.orange
                }
                .frame(height: 180)
                .recordFrame("carousel", in: recorder)
            }
        )

        XCTAssertEqual(recorder.frame(of: "carousel").height, 180, accuracy: 0.5)
    }

    func testCarouselFillsAFixedContainer() {
        let recorder = FrameRecorder()
        _ = HostedView(
            ParallaxCarousel(items) { _ in
                Color.orange
            }
            .recordFrame("carousel", in: recorder)
            .frame(height: 320)
        )

        XCTAssertEqual(recorder.frame(of: "carousel").height, 320, accuracy: 0.5)
    }
}
