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

    func testFadeFollowsTheDistanceOfAStyle() {
        let title = StretchyHeaderTitle(title: "Title", scrollOffset: -50, style: StretchyHeaderTitleStyle(fadeOutDistance: 200))

        XCTAssertEqual(title.opacity, 0.75, accuracy: 0.0001)
    }

    // MARK: Style

    func testStyleDefaults() {
        let style = StretchyHeaderTitleStyle()

        XCTAssertEqual(style.titleFont, .title.bold())
        XCTAssertEqual(style.subtitleFont, .subheadline)
        XCTAssertEqual(style.color, .white)
        XCTAssertEqual(style.spacing, 8)
        XCTAssertEqual(style.padding, EdgeInsets(top: 16, leading: 36, bottom: 76, trailing: 16))
        XCTAssertEqual(style.fadeOutDistance, 100)
    }

    // MARK: On screen

    func testDefaultTitleKeepsTheSizeItHadBeforeStyles() {
        let recorder = FrameRecorder()
        _ = HostedView(
            VStack(alignment: .leading) {
                StretchyHeaderTitle(title: "Explore the Alps", subtitle: "Summits and lakes", scrollOffset: 0)
                    .recordFrame("title", in: recorder)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Explore the Alps")
                        .font(.title)
                        .fontWeight(.bold)
                    Text("Summits and lakes")
                        .font(.subheadline)
                }
                .padding()
                .padding(.bottom, 60)
                .padding(.leading, 20)
                .recordFrame("reference", in: recorder)
            }
        )

        XCTAssertGreaterThan(recorder.frame(of: "title").height, 76)
        XCTAssertEqual(recorder.frame(of: "title").size.width, recorder.frame(of: "reference").size.width, accuracy: 0.5)
        XCTAssertEqual(recorder.frame(of: "title").size.height, recorder.frame(of: "reference").size.height, accuracy: 0.5)
    }

    func testTitleFollowsTheStylePadding() {
        let recorder = FrameRecorder()
        _ = HostedView(
            VStack(alignment: .leading) {
                StretchyHeaderTitle(title: "Explore the Alps", scrollOffset: 0)
                    .recordFrame("default", in: recorder)
                StretchyHeaderTitle(
                    title: "Explore the Alps",
                    scrollOffset: 0,
                    style: StretchyHeaderTitleStyle(padding: EdgeInsets(top: 16, leading: 36, bottom: 146, trailing: 16))
                )
                .recordFrame("raised", in: recorder)
            }
        )

        XCTAssertEqual(recorder.frame(of: "raised").height - recorder.frame(of: "default").height, 70, accuracy: 0.5)
    }

    // MARK: VoiceOver

    func testOnlyTheTitleIsAHeading() throws {
        let hosted = HostedView(
            StretchyHeaderTitle(title: "Explore the Alps", subtitle: "Summits and lakes", scrollOffset: 0)
        )

        let elements = hosted.accessibilityElements()
        let title = try XCTUnwrap(elements.first { $0.accessibilityLabel == "Explore the Alps" })
        let subtitle = try XCTUnwrap(elements.first { $0.accessibilityLabel == "Summits and lakes" })

        XCTAssertTrue(title.accessibilityTraits.contains(.header))
        XCTAssertFalse(subtitle.accessibilityTraits.contains(.header))
    }
}
