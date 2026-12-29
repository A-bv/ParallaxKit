import SwiftUI

/// The sizes, shadow and movement of the cards in a `ParallaxCarousel`.
public struct ParallaxCarouselStyle: Sendable {
    /// The shadow under each card.
    public struct Shadow: Sendable {
        public var color: Color
        public var radius: CGFloat
        public var x: CGFloat
        public var y: CGFloat

        public init(color: Color = .black.opacity(0.3), radius: CGFloat = 9, x: CGFloat = 5, y: CGFloat = 10) {
            self.color = color
            self.radius = radius
            self.x = x
            self.y = y
        }
    }

    /// The height a carousel takes where nothing gives it one, such as inside a vertical scroll view.
    static let defaultCarouselHeight: CGFloat = 260

    public var cardSpacing: CGFloat
    /// The space before the first card and after the last one.
    public var horizontalPadding: CGFloat
    /// How much narrower a card is than the carousel, so the edge of the next card shows.
    public var cardWidthInset: CGFloat
    /// The widest a card can be, so it doesn't stretch on a wide screen. With `nil`, there is no limit.
    public var maxCardWidth: CGFloat?
    public var cornerRadius: CGFloat
    /// The furthest a picture moves inside its card during a swipe. With 0, it stays still.
    public var parallaxDistance: CGFloat
    /// The scale of a card that is partly off screen. With 1, every card keeps its full size.
    public var unfocusedCardScale: CGFloat
    public var shadow: Shadow
    /// The height left free under the cards, so their shadow is not cut.
    public var shadowSpace: CGFloat

    public init(
        cardSpacing: CGFloat = 5,
        horizontalPadding: CGFloat = 30,
        cardWidthInset: CGFloat = 85,
        maxCardWidth: CGFloat? = nil,
        cornerRadius: CGFloat = 15,
        parallaxDistance: CGFloat = 100,
        unfocusedCardScale: CGFloat = 0.95,
        shadow: Shadow = Shadow(),
        shadowSpace: CGFloat = 30
    ) {
        self.cardSpacing = cardSpacing
        self.horizontalPadding = horizontalPadding
        self.cardWidthInset = cardWidthInset
        self.maxCardWidth = maxCardWidth
        self.cornerRadius = cornerRadius
        self.parallaxDistance = parallaxDistance
        self.unfocusedCardScale = unfocusedCardScale
        self.shadow = shadow
        self.shadowSpace = shadowSpace
    }

    /// With Reduce Motion, the pictures stay still in their cards and every card keeps its full size.
    func adapted(reducesMotion: Bool) -> ParallaxCarouselStyle {
        guard reducesMotion else { return self }

        var style = self
        style.parallaxDistance = 0
        style.unfocusedCardScale = 1
        return style
    }
}
