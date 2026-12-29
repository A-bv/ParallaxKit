import SwiftUI

/// A title and subtitle that fade as the page scrolls. VoiceOver reads the title as a heading.
public struct StretchyHeaderTitle: View {
    private let title: String
    private let subtitle: String
    private let scrollOffset: CGFloat
    private let style: StretchyHeaderTitleStyle

    public init(
        title: String,
        subtitle: String = "",
        scrollOffset: CGFloat,
        style: StretchyHeaderTitleStyle = StretchyHeaderTitleStyle()
    ) {
        self.title = title
        self.subtitle = subtitle
        self.scrollOffset = scrollOffset
        self.style = style
    }

    public init(title: String, subtitle: String = "", scrollOffset: CGFloat, fadeOutDistance: CGFloat) {
        self.init(
            title: title,
            subtitle: subtitle,
            scrollOffset: scrollOffset,
            style: StretchyHeaderTitleStyle(fadeOutDistance: fadeOutDistance)
        )
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: style.spacing) {
            Text(title)
                .font(style.titleFont)
                .accessibilityAddTraits(.isHeader)
            if !subtitle.isEmpty {
                Text(subtitle)
                    .font(style.subtitleFont)
            }
        }
        .foregroundStyle(style.color)
        .opacity(opacity)
        .padding(style.padding)
    }

    var opacity: Double {
        max(0, min(1, 1 - abs(scrollOffset) / style.fadeOutDistance))
    }
}
