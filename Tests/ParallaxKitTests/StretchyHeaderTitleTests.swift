import SwiftUI
import XCTest
@testable import ParallaxKit

@MainActor
final class StretchyHeaderTitleTests: XCTestCase {
    private func opacity(at scrollOffset: CGFloat, fadeOutDistance: CGFloat = 100) -> Double {
        StretchyHeaderTitle(title: "Title", scrollOffset: scrollOffset, fadeOutDistance: fadeOutDistance).opacity
    }

    func testTitleIsFullyVisibleAtRest() {
        XCTAssertEqual(opacity(at: 0), 1)
    }

    func testTitleFadesAsThePageScrollsUp() {
        XCTAssertEqual(opacity(at: -50), 0.5, accuracy: 0.0001)
    }

    func testTitleFadesTheSameWayWhenPulledDown() {
        XCTAssertEqual(opacity(at: 50), 0.5, accuracy: 0.0001)
    }

    func testTitleIsHiddenAtTheFadeOutDistanceAndBeyond() {
        XCTAssertEqual(opacity(at: -100), 0)
        XCTAssertEqual(opacity(at: -300), 0)
        XCTAssertEqual(opacity(at: 300), 0)
    }

    func testFadeFollowsACustomDistance() {
        XCTAssertEqual(opacity(at: -50, fadeOutDistance: 200), 0.75, accuracy: 0.0001)
    }
}
