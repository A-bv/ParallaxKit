import SwiftUI

/// A header picture that stretches when the user pulls down, for your own vertical `ScrollView`.
public struct StretchyHeader<Background: View, Overlay: View>: View {
    private let parallaxIntensity: CGFloat
    private let pinsToTop: Bool
    private let background: Background
    private let overlay: (CGFloat) -> Overlay

    @Environment(\.accessibilityReduceMotion) private var reducesMotion

    /// - Parameters:
    ///   - parallaxIntensity: How much the picture lags behind the page. With 0 it moves with the page, with 1 it stays still.
    ///   - pinsToTop: Whether the picture stays at the top when the user pulls down, so no gap opens above it.
    ///   - overlay: What shows over the picture. It receives how far the page has moved: positive when pulled down, negative when scrolled up.
    public init(
        parallaxIntensity: CGFloat = StretchyHeaderDefaults.parallaxIntensity,
        pinsToTop: Bool = StretchyHeaderDefaults.pinsToTop,
        @ViewBuilder background: () -> Background,
        @ViewBuilder overlay: @escaping (_ scrollOffset: CGFloat) -> Overlay
    ) {
        self.parallaxIntensity = parallaxIntensity
        self.pinsToTop = pinsToTop
        self.background = background()
        self.overlay = overlay
    }

    public var body: some View {
        GeometryReader { geometry in
            let scrollOffset = geometry.frame(in: .scrollView).minY

            background
                .frame(width: geometry.size.width, height: stretchedHeight(geometry.size.height, scrollOffset: scrollOffset))
                .offset(y: verticalOffset(for: scrollOffset, reducesMotion: reducesMotion))
                .overlay(alignment: .bottomLeading) {
                    overlay(scrollOffset)
                        .offset(y: overlayOffset(for: scrollOffset))
                }
        }
    }

    func stretchedHeight(_ height: CGFloat, scrollOffset: CGFloat) -> CGFloat {
        height + max(0, scrollOffset)
    }

    /// With Reduce Motion, the picture scrolls with the page. It still stretches when pulled down:
    /// that follows the finger, and without it a gap would open above the picture.
    func verticalOffset(for scrollOffset: CGFloat, reducesMotion: Bool = false) -> CGFloat {
        if scrollOffset < 0 {
            return reducesMotion ? 0 : -scrollOffset * parallaxIntensity
        }
        return pinsToTop ? -scrollOffset : 0
    }

    /// Keeps the overlay on a pinned picture, whose frame grows downward before it is moved back up.
    func overlayOffset(for scrollOffset: CGFloat) -> CGFloat {
        scrollOffset > 0 && pinsToTop ? -scrollOffset : 0
    }
}

public extension StretchyHeader where Overlay == EmptyView {
    init(
        parallaxIntensity: CGFloat = StretchyHeaderDefaults.parallaxIntensity,
        pinsToTop: Bool = StretchyHeaderDefaults.pinsToTop,
        @ViewBuilder background: () -> Background
    ) {
        self.init(parallaxIntensity: parallaxIntensity, pinsToTop: pinsToTop, background: background) { _ in
            EmptyView()
        }
    }
}

public extension StretchyHeader where Overlay == StretchyHeaderTitle {
    init(
        title: String,
        subtitle: String = "",
        titleStyle: StretchyHeaderTitleStyle = StretchyHeaderTitleStyle(),
        parallaxIntensity: CGFloat = StretchyHeaderDefaults.parallaxIntensity,
        pinsToTop: Bool = StretchyHeaderDefaults.pinsToTop,
        @ViewBuilder background: () -> Background
    ) {
        self.init(parallaxIntensity: parallaxIntensity, pinsToTop: pinsToTop, background: background) { scrollOffset in
            StretchyHeaderTitle(title: title, subtitle: subtitle, scrollOffset: scrollOffset, style: titleStyle)
        }
    }
}

#Preview {
    ScrollView {
        StretchyHeader(title: "Fly the future", subtitle: "Pull down to stretch, scroll up to fade.") {
            LinearGradient(colors: [.blue, .teal], startPoint: .top, endPoint: .bottom)
        }
        .frame(height: 400)

        ForEach(0..<20) { index in
            Text("Row \(index)")
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
        }
    }
    .ignoresSafeArea(edges: .top)
}
