import SwiftUI

struct ParallaxCard<Background: View, Overlay: View>: View {
    let containerSize: CGSize
    let style: ParallaxCarouselStyle
    @ViewBuilder let background: () -> Background
    @ViewBuilder let overlay: () -> Overlay

    var cardWidth: CGFloat {
        max(0, containerSize.width - style.cardWidthInset)
    }

    var cardHeight: CGFloat {
        max(0, containerSize.height - style.shadowSpace)
    }

    var body: some View {
        GeometryReader { geometry in
            background()
                .frame(width: cardWidth + 2 * style.parallaxDistance, height: cardHeight)
                .offset(x: parallaxShift(minX: geometry.frame(in: .scrollView(axis: .horizontal)).minX))
                .frame(width: cardWidth, height: cardHeight)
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

    func parallaxShift(minX: CGFloat) -> CGFloat {
        let cardStep = cardWidth + style.cardSpacing
        guard cardStep > 0 else { return 0 }

        let distanceFromRest = minX - style.horizontalPadding
        let progress = distanceFromRest / cardStep
        return -min(max(progress, -1), 1) * style.parallaxDistance
    }
}
