import SwiftUI
import XCTest
@testable import ParallaxKit

@MainActor
final class StretchyHeaderLayoutTests: XCTestCase {
    private func hostedHeader(recorder: FrameRecorder) -> HostedView {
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
}
