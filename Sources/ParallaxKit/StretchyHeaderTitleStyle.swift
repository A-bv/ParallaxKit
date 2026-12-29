import SwiftUI

/// The fonts, color, spacing and fade of a `StretchyHeaderTitle`.
public struct StretchyHeaderTitleStyle: Sendable {
    public var titleFont: Font
    public var subtitleFont: Font
    public var color: Color
    /// The space between the title and the subtitle.
    public var spacing: CGFloat
    public var padding: EdgeInsets
    /// How far the page scrolls before the title is fully faded. With `.infinity`, it never fades.
    public var fadeOutDistance: CGFloat

    public init(
        titleFont: Font = .title.bold(),
        subtitleFont: Font = .subheadline,
        color: Color = .white,
        spacing: CGFloat = 8,
        padding: EdgeInsets = EdgeInsets(top: 16, leading: 36, bottom: 76, trailing: 16),
        fadeOutDistance: CGFloat = 100
    ) {
        self.titleFont = titleFont
        self.subtitleFont = subtitleFont
        self.color = color
        self.spacing = spacing
        self.padding = padding
        self.fadeOutDistance = fadeOutDistance
    }
}
