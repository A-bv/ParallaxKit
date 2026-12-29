import SwiftUI

public struct StretchyHeaderTitleStyle: Sendable {
    public var titleFont: Font
    public var subtitleFont: Font
    public var color: Color
    public var spacing: CGFloat
    public var padding: EdgeInsets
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
