import SwiftUI
import XCTest
@testable import ParallaxKit

@MainActor
final class ParallaxCarouselTests: XCTestCase {
    private let containerSize = CGSize(width: 390, height: 260)

    private func card(
        in containerSize: CGSize? = nil,
        style: ParallaxCarouselStyle = ParallaxCarouselStyle()
    ) -> ParallaxCard<Color, EmptyView> {
        ParallaxCard(containerSize: containerSize ?? self.containerSize, style: style) {
            Color.clear
        } overlay: {
            EmptyView()
        }
    }

    /// Distance between the leading edges of two neighboring cards.
    private func step(_ style: ParallaxCarouselStyle = ParallaxCarouselStyle()) -> CGFloat {
        card(style: style).cardWidth + style.cardSpacing
    }

    // MARK: Card size

    func testCardIsNarrowerThanTheCarouselByTheWidthInset() {
        XCTAssertEqual(card().cardWidth, 305)
    }

    func testCardIsNeverWiderThanItsMaximumWidth() {
        let style = ParallaxCarouselStyle(maxCardWidth: 312)

        XCTAssertEqual(card(in: CGSize(width: 750, height: 260), style: style).cardWidth, 312)
        XCTAssertEqual(card(in: CGSize(width: 390, height: 260), style: style).cardWidth, 305)
    }

    func testCardLeavesRoomForItsShadowBelow() {
        XCTAssertEqual(card().cardHeight, 230)
    }

    func testCardSizeIsNeverNegativeInATooSmallCarousel() {
        let tiny = card(in: CGSize(width: 10, height: 10))

        XCTAssertEqual(tiny.cardWidth, 0)
        XCTAssertEqual(tiny.cardHeight, 0)
    }

    // MARK: Image shift

    func testImageIsCenteredWhenTheCardIsAtRest() {
        XCTAssertEqual(card().parallaxShift(leadingX: 30), 0)
    }

    func testImageShiftsAgainstTheSwipeForTheNextCard() {
        XCTAssertEqual(card().parallaxShift(leadingX: 30 + step()), -100)
    }

    func testImageShiftsTheOtherWayForThePreviousCard() {
        XCTAssertEqual(card().parallaxShift(leadingX: 30 - step()), 100)
    }

    func testImageShiftGrowsEvenlyDuringTheSwipe() {
        XCTAssertEqual(card().parallaxShift(leadingX: 30 + step() / 2), -50, accuracy: 0.0001)
    }

    func testImageShiftStopsAtTheParallaxDistance() {
        XCTAssertEqual(card().parallaxShift(leadingX: 30 + 3 * step()), -100)
        XCTAssertEqual(card().parallaxShift(leadingX: 30 - 3 * step()), 100)
    }

    func testImageDoesNotShiftWhenCardsHaveNoWidth() {
        let style = ParallaxCarouselStyle(cardSpacing: 0)

        XCTAssertEqual(card(in: CGSize(width: 10, height: 10), style: style).parallaxShift(leadingX: 200), 0)
    }

    func testImageShiftFollowsACustomStyle() {
        let style = ParallaxCarouselStyle(cardSpacing: 10, horizontalPadding: 20, cardWidthInset: 90, parallaxDistance: 40)

        XCTAssertEqual(card(style: style).parallaxShift(leadingX: 20), 0)
        XCTAssertEqual(card(style: style).parallaxShift(leadingX: 20 + step(style)), -40)
    }

    // MARK: Style

    func testStyleDefaults() {
        let style = ParallaxCarouselStyle()

        XCTAssertEqual(style.cardSpacing, 5)
        XCTAssertEqual(style.horizontalPadding, 30)
        XCTAssertEqual(style.cardWidthInset, 85)
        XCTAssertNil(style.maxCardWidth)
        XCTAssertEqual(style.cornerRadius, 15)
        XCTAssertEqual(style.parallaxDistance, 100)
        XCTAssertEqual(style.unfocusedCardScale, 0.95)
        XCTAssertEqual(style.shadowSpace, 30)
        XCTAssertEqual(style.shadow.color, .black.opacity(0.3))
        XCTAssertEqual(style.shadow.radius, 9)
        XCTAssertEqual(style.shadow.x, 5)
        XCTAssertEqual(style.shadow.y, 10)
    }

    func testStyleKeepsCustomValues() {
        let style = ParallaxCarouselStyle(cornerRadius: 24, unfocusedCardScale: 0.8, shadow: .init(radius: 2, x: 0, y: 1))

        XCTAssertEqual(style.cornerRadius, 24)
        XCTAssertEqual(style.unfocusedCardScale, 0.8)
        XCTAssertEqual(style.shadow.radius, 2)
        XCTAssertEqual(style.shadow.x, 0)
        XCTAssertEqual(style.shadow.y, 1)
    }

    // MARK: Reduce Motion

    func testReduceMotionStopsTheImageShiftAndTheCardScale() {
        let style = ParallaxCarouselStyle(cornerRadius: 24).adapted(reducesMotion: true)

        XCTAssertEqual(card(style: style).parallaxShift(leadingX: 30 + step()), 0)
        XCTAssertEqual(style.unfocusedCardScale, 1)
        XCTAssertEqual(style.cornerRadius, 24)
    }

    func testStyleIsUnchangedWithoutReduceMotion() {
        let style = ParallaxCarouselStyle(parallaxDistance: 40, unfocusedCardScale: 0.8).adapted(reducesMotion: false)

        XCTAssertEqual(style.parallaxDistance, 40)
        XCTAssertEqual(style.unfocusedCardScale, 0.8)
    }
}
