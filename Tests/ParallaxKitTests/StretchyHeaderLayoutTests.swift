import SwiftUI
import XCTest
@testable import ParallaxKit

@MainActor
final class StretchyHeaderLayoutTests: XCTestCase {
    private func hostedHeader(recorder: FrameRecorder, reducesMotion: Bool = false) -> HostedView {
        HostedView(
            ScrollView {
                StretchyHeader {
                    Color.blue.recordFrame("picture", in: recorder)
                } overlay: { _ in
                    Text("Badge").recordFrame("overlay", in: recorder)
                }
                .frame(height: 400)

                Color.clear.frame(height: 1000)
            }
            .ignoresSafeArea(edges: .top)
            .reduceMotion(reducesMotion)
        )
    }

    func testOverlaySitsAtTheBottomOfThePictureAtRest() {
        let recorder = FrameRecorder()
        _ = hostedHeader(recorder: recorder)

        XCTAssertEqual(recorder.frame(of: "picture").height, 400, accuracy: 0.5)
        XCTAssertEqual(recorder.frame(of: "overlay").maxY, recorder.frame(of: "picture").maxY, accuracy: 0.5)
    }

    func testOverlayStaysAtTheBottomOfThePictureWhenPulledDown() {
        let recorder = FrameRecorder()
        let hosted = hostedHeader(recorder: recorder)

        hosted.pullDown(by: 80)

        XCTAssertEqual(recorder.frame(of: "picture").minY, 0, accuracy: 0.5)
        XCTAssertEqual(recorder.frame(of: "picture").height, 480, accuracy: 0.5)
        XCTAssertEqual(recorder.frame(of: "overlay").maxY, recorder.frame(of: "picture").maxY, accuracy: 0.5)
    }

    // MARK: Long titles

    private func headerHeight(title: String, textSize: DynamicTypeSize) -> CGFloat {
        let recorder = FrameRecorder()
        _ = HostedView(
            StretchyHeaderScrollView(title: title, subtitle: title) {
                Color.blue.recordFrame("picture", in: recorder)
            } content: {
                Text("Content")
            }
            .dynamicTypeSize(textSize)
        )
        return recorder.frame(of: "picture").height
    }

    private func titleHeight(title: String, textSize: DynamicTypeSize) -> CGFloat {
        let recorder = FrameRecorder()
        _ = HostedView(
            StretchyHeaderTitle(title: title, subtitle: title, scrollOffset: 0)
                .fixedSize(horizontal: false, vertical: true)
                .recordFrame("title", in: recorder)
                .dynamicTypeSize(textSize)
        )
        return recorder.frame(of: "title").height
    }

    func testHeaderKeepsItsHeightWhenTheTitleFits() {
        XCTAssertEqual(headerHeight(title: "Explore the Alps", textSize: .large), 400, accuracy: 0.5)
    }

    func testHeaderGrowsForALongTitleAtTheLargestTextSize() {
        let title = "Explore the Alps from the summits to the lakes"
        let neededHeight = titleHeight(title: title, textSize: .accessibility5)

        XCTAssertGreaterThan(neededHeight, 400)
        XCTAssertGreaterThanOrEqual(headerHeight(title: title, textSize: .accessibility5), neededHeight)
    }

    // MARK: Reduce Motion

    func testPictureMovesSlowerThanThePageWithoutReduceMotion() {
        let recorder = FrameRecorder()
        let hosted = hostedHeader(recorder: recorder)

        hosted.scrollUp(by: 120)

        XCTAssertEqual(recorder.frame(of: "picture").minY, -60, accuracy: 0.5)
    }

    func testPictureMovesWithThePageWithReduceMotion() {
        let recorder = FrameRecorder()
        let hosted = hostedHeader(recorder: recorder, reducesMotion: true)

        hosted.scrollUp(by: 120)

        XCTAssertEqual(recorder.frame(of: "picture").minY, -120, accuracy: 0.5)
    }

    func testPictureStillStretchesWithReduceMotion() {
        let recorder = FrameRecorder()
        let hosted = hostedHeader(recorder: recorder, reducesMotion: true)

        hosted.pullDown(by: 80)

        XCTAssertEqual(recorder.frame(of: "picture").minY, 0, accuracy: 0.5)
        XCTAssertEqual(recorder.frame(of: "picture").height, 480, accuracy: 0.5)
    }
}
