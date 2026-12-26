import SwiftUI
import XCTest
@testable import ParallaxKit

@MainActor
final class StretchyHeaderTests: XCTestCase {
    private func header(parallaxIntensity: CGFloat = 0.5, pinsToTop: Bool = true) -> StretchyHeader<Color, EmptyView> {
        StretchyHeader(parallaxIntensity: parallaxIntensity, pinsToTop: pinsToTop) {
            Color.clear
        }
    }

    // MARK: At rest

    func testHeaderAtRestKeepsItsHeightAndPosition() {
        XCTAssertEqual(header().stretchedHeight(400, scrollOffset: 0), 400)
        XCTAssertEqual(header().verticalOffset(for: 0), 0)
    }

    // MARK: Pulling down

    func testPullingDownAddsThePullDistanceToTheHeight() {
        XCTAssertEqual(header().stretchedHeight(400, scrollOffset: 80), 480)
    }

    func testPullingDownKeepsAPinnedHeaderAtTheTop() {
        XCTAssertEqual(header(pinsToTop: true).verticalOffset(for: 80), -80)
    }

    func testPullingDownLetsAnUnpinnedHeaderFollowThePage() {
        XCTAssertEqual(header(pinsToTop: false).verticalOffset(for: 80), 0)
    }

    func testPullingDownKeepsTheOverlayOnAPinnedPicture() {
        XCTAssertEqual(header(pinsToTop: true).overlayOffset(for: 80), -80)
    }

    func testPullingDownLeavesTheOverlayOfAnUnpinnedHeaderInPlace() {
        XCTAssertEqual(header(pinsToTop: false).overlayOffset(for: 80), 0)
    }

    // MARK: Scrolling up

    func testScrollingUpDoesNotStretchTheHeader() {
        XCTAssertEqual(header().stretchedHeight(400, scrollOffset: -120), 400)
    }

    func testScrollingUpMovesTheHeaderSlowerThanThePage() {
        XCTAssertEqual(header(parallaxIntensity: 0.5).verticalOffset(for: -120), 60)
    }

    func testZeroIntensityScrollsTheHeaderWithThePage() {
        XCTAssertEqual(header(parallaxIntensity: 0).verticalOffset(for: -120), 0)
    }

    func testFullIntensityHoldsTheHeaderInPlace() {
        XCTAssertEqual(header(parallaxIntensity: 1).verticalOffset(for: -120), 120)
    }

    func testScrollingUpLeavesTheOverlayWithThePage() {
        XCTAssertEqual(header().overlayOffset(for: 0), 0)
        XCTAssertEqual(header().overlayOffset(for: -120), 0)
    }

    func testScrollingUpIgnoresPinning() {
        XCTAssertEqual(header(pinsToTop: false).verticalOffset(for: -120), 60)
    }

    // MARK: Reduce Motion

    func testReduceMotionScrollsTheHeaderWithThePage() {
        XCTAssertEqual(header(parallaxIntensity: 0.5).verticalOffset(for: -120, reducesMotion: true), 0)
    }

    func testReduceMotionKeepsAPinnedHeaderAtTheTopWhenPulledDown() {
        XCTAssertEqual(header(pinsToTop: true).verticalOffset(for: 80, reducesMotion: true), -80)
    }
}
