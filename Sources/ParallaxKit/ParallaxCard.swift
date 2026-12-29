import SwiftUI

struct ParallaxCard<Background: View, Overlay: View>: View {
    let containerSize: CGSize
    let style: ParallaxCarouselStyle
    @ViewBuilder let background: () -> Background
    @ViewBuilder let overlay: () -> Overlay

    @Environment(\.layoutDirection) private var layoutDirection

    var cardWidth: CGFloat {
        max(0, min(containerSize.width - style.cardWidthInset, style.maxCardWidth ?? .infinity))
    }

    var cardHeight: CGFloat {
        max(0, containerSize.height - style.shadowSpace)
    }

    var body: some View {
        GeometryReader { geometry in
            background()
                .frame(width: cardWidth + 2 * style.parallaxDistance, height: cardHeight)
                .offset(x: parallaxShift(leadingX: leadingX(of: geometry.frame(in: .scrollView(axis: .horizontal)))))
                .frame(width: cardWidth, height: cardHeight)
                // Clipping hides the sides of the picture but still lets them take the taps meant for a neighboring card.
                .contentShape(Rectangle())
                .overlay {
                    overlay()
                }
                .clipShape(RoundedRectangle(cornerRadius: style.cornerRadius))
                .shadow(color: style.shadow.color, radius: style.shadow.radius, x: style.shadow.x, y: style.shadow.y)
        }
        .frame(width: cardWidth, height: containerSize.height)
        // Without this, VoiceOver reads the first text of every card, then the second text of every card.
        .accessibilityElement(children: .contain)
        .scrollTransition(.interactive, axis: .horizontal) { [unfocusedCardScale = style.unfocusedCardScale] view, phase in
            view.scaleEffect(phase.isIdentity ? 1 : unfocusedCardScale)
        }
    }

    /// The distance from the side where reading starts. SwiftUI mirrors offsets in a right-to-left language,
    /// so the shift has to be worked out from that side too.
    private func leadingX(of frame: CGRect) -> CGFloat {
        layoutDirection == .rightToLeft ? containerSize.width - frame.maxX : frame.minX
    }

    func parallaxShift(leadingX: CGFloat) -> CGFloat {
        let cardStep = cardWidth + style.cardSpacing
        guard cardStep > 0 else { return 0 }

        let distanceFromRest = leadingX - style.horizontalPadding
        let progress = distanceFromRest / cardStep
        return -min(max(progress, -1), 1) * style.parallaxDistance
    }
}
