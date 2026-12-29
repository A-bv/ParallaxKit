import SwiftUI
import XCTest
@testable import ParallaxKit

@MainActor
final class StretchyHeaderScrollViewTests: XCTestCase {
    /// The space SwiftUI leaves between two views of a scroll view.
    private let defaultSpacing: CGFloat = 8

    private func hostedPage(recorder: FrameRecorder, overlap: CGFloat = 40, cardMinHeight: CGFloat = 0) -> HostedView {
        HostedView(
            StretchyHeaderScrollView(headerHeight: 300, overlap: overlap, cardMinHeight: cardMinHeight, contentTopPadding: 20) {
                Color.blue.recordFrame("picture", in: recorder)
            } headerOverlay: { _ in
                EmptyView()
            } content: {
                Color.green.frame(height: 200).recordFrame("content", in: recorder)
            } footer: {
                Color.gray.frame(height: 900).recordFrame("footer", in: recorder)
            }
        )
    }

    func testCardCoversTheBottomOfTheHeaderAtRest() {
        let recorder = FrameRecorder()
        _ = hostedPage(recorder: recorder)

        XCTAssertEqual(recorder.frame(of: "picture").maxY, 300, accuracy: 0.5)
        XCTAssertEqual(recorder.frame(of: "content").minY, 300 - 40 + 20, accuracy: 0.5)
    }

    func testCardStartsBelowTheHeaderWithoutOverlap() {
        let recorder = FrameRecorder()
        _ = hostedPage(recorder: recorder, overlap: 0)

        XCTAssertEqual(recorder.frame(of: "content").minY, 300 + 20, accuracy: 0.5)
    }

    func testCardSlidesOverTheHeaderWhenThePageScrolls() {
        let recorder = FrameRecorder()
        let hosted = hostedPage(recorder: recorder)

        hosted.scrollUp(by: 100)

        XCTAssertEqual(recorder.frame(of: "content").minY, 180, accuracy: 0.5)
        XCTAssertEqual(recorder.frame(of: "picture").maxY, 250, accuracy: 0.5)
    }

    func testFooterComesRightAfterTheCard() {
        let recorder = FrameRecorder()
        _ = hostedPage(recorder: recorder)

        XCTAssertEqual(recorder.frame(of: "footer").minY, recorder.frame(of: "content").maxY + defaultSpacing, accuracy: 0.5)
    }

    func testFooterComesAfterTheMinimumHeightOfTheCard() {
        let recorder = FrameRecorder()
        _ = hostedPage(recorder: recorder, cardMinHeight: 500)

        XCTAssertEqual(recorder.frame(of: "footer").minY, 300 - 40 + 500 + defaultSpacing, accuracy: 0.5)
    }
}
