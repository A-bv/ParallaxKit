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

    // MARK: Card creation

    func testCardsAreCreatedOnlyWhenTheyComeNearTheScreen() {
        let recorder = FrameRecorder()
        let hosted = HostedView(
            ParallaxCarousel((0..<100).map(Item.init)) { item in
                Color.orange.recordFrame("picture \(item.id)", in: recorder)
            } overlay: { item in
                Color.clear.recordFrame("card \(item.id)", in: recorder)
            }
            .frame(height: 260)
        )

        XCTAssertEqual(recorder.frame(of: "card 0"), CGRect(x: 30, y: recorder.frame(of: "card 0").minY, width: 305, height: 230))
        XCTAssertTrue(recorder.frame(of: "card 50").isNull)

        hosted.swipe(by: 50 * 310)

        XCTAssertEqual(recorder.frame(of: "card 50").minX, 30, accuracy: 0.5)
        XCTAssertEqual(recorder.frame(of: "card 50").height, 230, accuracy: 0.5)
    }

    // MARK: Right-to-left languages

    func testPictureIsCenteredInItsCardAtRestInARightToLeftLanguage() {
        let recorder = FrameRecorder()
        _ = HostedView(
            ParallaxCarousel(items) { item in
                Color.orange.recordFrame("picture \(item.id)", in: recorder)
            } overlay: { item in
                Color.clear.recordFrame("card \(item.id)", in: recorder)
            }
            .frame(height: 260)
            .environment(\.layoutDirection, .rightToLeft)
        )

        XCTAssertEqual(recorder.frame(of: "card 0").maxX, 360, accuracy: 0.5)
        XCTAssertEqual(recorder.frame(of: "picture 0").midX, recorder.frame(of: "card 0").midX, accuracy: 0.5)
    }

    func testPictureShiftsAgainstTheSwipeInARightToLeftLanguage() {
        let recorder = FrameRecorder()
        let hosted = HostedView(
            ParallaxCarousel(items) { item in
                Color.orange.recordFrame("picture \(item.id)", in: recorder)
            } overlay: { item in
                Color.clear.recordFrame("card \(item.id)", in: recorder)
            }
            .frame(height: 260)
            .environment(\.layoutDirection, .rightToLeft)
        )
        let restingCard = recorder.frame(of: "card 0")

        hosted.swipe(by: -155)

        XCTAssertEqual(recorder.frame(of: "card 0").midX - restingCard.midX, 155, accuracy: 3)
        XCTAssertEqual(recorder.frame(of: "picture 0").midX - recorder.frame(of: "card 0").midX, -50, accuracy: 3)
    }

    // MARK: Reduce Motion

    /// How far the center of the first card's picture is from the center of its card, halfway through a swipe.
    private func pictureShiftDuringASwipe(reducesMotion: Bool) -> CGFloat {
        let recorder = FrameRecorder()
        let hosted = HostedView(
            ParallaxCarousel(items) { item in
                Color.orange.recordFrame("picture \(item.id)", in: recorder)
            } overlay: { item in
                Color.clear.recordFrame("card \(item.id)", in: recorder)
            }
            .frame(height: 260)
            .reduceMotion(reducesMotion)
        )

        hosted.swipe(by: 155)

        return recorder.frame(of: "picture 0").midX - recorder.frame(of: "card 0").midX
    }

    func testPictureShiftsInItsCardWithoutReduceMotion() {
        XCTAssertEqual(pictureShiftDuringASwipe(reducesMotion: false), 50, accuracy: 3)
    }

    func testPictureStaysStillInItsCardWithReduceMotion() {
        XCTAssertEqual(pictureShiftDuringASwipe(reducesMotion: true), 0, accuracy: 0.5)
    }
}
