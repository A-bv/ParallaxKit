import SwiftUI

public struct ParallaxCarouselStyle: Sendable {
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
    public var horizontalPadding: CGFloat
    public var cardWidthInset: CGFloat
    public var cornerRadius: CGFloat
    public var parallaxDistance: CGFloat
    public var unfocusedCardScale: CGFloat
    public var shadow: Shadow
    public var shadowSpace: CGFloat

    public init(
        cardSpacing: CGFloat = 5,
        horizontalPadding: CGFloat = 30,
        cardWidthInset: CGFloat = 85,
        cornerRadius: CGFloat = 15,
        parallaxDistance: CGFloat = 100,
        unfocusedCardScale: CGFloat = 0.95,
        shadow: Shadow = Shadow(),
        shadowSpace: CGFloat = 30
    ) {
        self.cardSpacing = cardSpacing
        self.horizontalPadding = horizontalPadding
        self.cardWidthInset = cardWidthInset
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
