import SwiftUI

public struct StretchyHeaderScrollView<Background: View, HeaderOverlay: View, Content: View, Footer: View>: View {
    private let headerHeight: CGFloat
    private let overlap: CGFloat
    private let cornerRadius: CGFloat
    private let cardColor: Color
    private let cardMinHeight: CGFloat
    private let contentTopPadding: CGFloat
    private let parallaxIntensity: CGFloat
    private let pinsToTop: Bool
    private let showsIndicators: Bool
    private let background: Background
    private let headerOverlay: (CGFloat) -> HeaderOverlay
    private let content: Content
    private let footer: Footer

    /// The built-in title, when there is one. The header grows to fit it instead of cutting it.
    private var builtInTitle: StretchyHeaderTitle?

    public init(
        headerHeight: CGFloat = StretchyHeaderDefaults.headerHeight,
        overlap: CGFloat = StretchyHeaderDefaults.overlap,
        cornerRadius: CGFloat = StretchyHeaderDefaults.cornerRadius,
        cardColor: Color = StretchyHeaderDefaults.cardColor,
        cardMinHeight: CGFloat = StretchyHeaderDefaults.cardMinHeight,
        contentTopPadding: CGFloat = StretchyHeaderDefaults.contentTopPadding,
        parallaxIntensity: CGFloat = StretchyHeaderDefaults.parallaxIntensity,
        pinsToTop: Bool = StretchyHeaderDefaults.pinsToTop,
        showsIndicators: Bool = StretchyHeaderDefaults.showsIndicators,
        @ViewBuilder background: () -> Background,
        @ViewBuilder headerOverlay: @escaping (_ scrollOffset: CGFloat) -> HeaderOverlay,
        @ViewBuilder content: () -> Content,
        @ViewBuilder footer: () -> Footer
    ) {
        self.headerHeight = headerHeight
        self.overlap = overlap
        self.cornerRadius = cornerRadius
        self.cardColor = cardColor
        self.cardMinHeight = cardMinHeight
        self.contentTopPadding = contentTopPadding
        self.parallaxIntensity = parallaxIntensity
        self.pinsToTop = pinsToTop
        self.showsIndicators = showsIndicators
        self.background = background()
        self.headerOverlay = headerOverlay
        self.content = content()
        self.footer = footer()
    }

    public var body: some View {
        if let builtInTitle {
            GeometryReader { geometry in
                scrollView {
                    // An invisible copy of the title gives the header its height, below the status bar.
                    builtInTitle
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, geometry.safeAreaInsets.top)
                        .frame(maxWidth: .infinity, minHeight: headerHeight, alignment: .bottomLeading)
                        .hidden()
                        .overlay { header }
                }
            }
        } else {
            scrollView {
                header.frame(height: headerHeight)
            }
        }
    }

    private var header: some View {
        StretchyHeader(parallaxIntensity: parallaxIntensity, pinsToTop: pinsToTop) {
            background
        } overlay: { scrollOffset in
            headerOverlay(scrollOffset)
        }
    }

    private func scrollView(@ViewBuilder header: () -> some View) -> some View {
        ScrollView(.vertical, showsIndicators: showsIndicators) {
            header()

            Spacer(minLength: -overlap)

            card

            footer
        }
        .ignoresSafeArea(edges: .top)
    }

    private var card: some View {
        VStack(spacing: 0) {
            content
        }
        .padding(.top, contentTopPadding)
        .frame(maxWidth: .infinity, minHeight: cardMinHeight, alignment: .top)
        .background(cardColor, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

public extension StretchyHeaderScrollView where Footer == EmptyView {
    init(
        headerHeight: CGFloat = StretchyHeaderDefaults.headerHeight,
        overlap: CGFloat = StretchyHeaderDefaults.overlap,
        cornerRadius: CGFloat = StretchyHeaderDefaults.cornerRadius,
        cardColor: Color = StretchyHeaderDefaults.cardColor,
        cardMinHeight: CGFloat = StretchyHeaderDefaults.cardMinHeight,
        contentTopPadding: CGFloat = StretchyHeaderDefaults.contentTopPadding,
        parallaxIntensity: CGFloat = StretchyHeaderDefaults.parallaxIntensity,
        pinsToTop: Bool = StretchyHeaderDefaults.pinsToTop,
        showsIndicators: Bool = StretchyHeaderDefaults.showsIndicators,
        @ViewBuilder background: () -> Background,
        @ViewBuilder headerOverlay: @escaping (_ scrollOffset: CGFloat) -> HeaderOverlay,
        @ViewBuilder content: () -> Content
    ) {
        self.init(
            headerHeight: headerHeight,
            overlap: overlap,
            cornerRadius: cornerRadius,
            cardColor: cardColor,
            cardMinHeight: cardMinHeight,
            contentTopPadding: contentTopPadding,
            parallaxIntensity: parallaxIntensity,
            pinsToTop: pinsToTop,
            showsIndicators: showsIndicators,
            background: background,
            headerOverlay: headerOverlay,
            content: content
        ) {
            EmptyView()
        }
    }
}

public extension StretchyHeaderScrollView where HeaderOverlay == StretchyHeaderTitle {
    init(
        title: String,
        subtitle: String = "",
        titleStyle: StretchyHeaderTitleStyle = StretchyHeaderTitleStyle(),
        headerHeight: CGFloat = StretchyHeaderDefaults.headerHeight,
        overlap: CGFloat = StretchyHeaderDefaults.overlap,
        cornerRadius: CGFloat = StretchyHeaderDefaults.cornerRadius,
        cardColor: Color = StretchyHeaderDefaults.cardColor,
        cardMinHeight: CGFloat = StretchyHeaderDefaults.cardMinHeight,
        contentTopPadding: CGFloat = StretchyHeaderDefaults.contentTopPadding,
        parallaxIntensity: CGFloat = StretchyHeaderDefaults.parallaxIntensity,
        pinsToTop: Bool = StretchyHeaderDefaults.pinsToTop,
        showsIndicators: Bool = StretchyHeaderDefaults.showsIndicators,
        @ViewBuilder background: () -> Background,
        @ViewBuilder content: () -> Content,
        @ViewBuilder footer: () -> Footer
    ) {
        self.init(
            headerHeight: headerHeight,
            overlap: overlap,
            cornerRadius: cornerRadius,
            cardColor: cardColor,
            cardMinHeight: cardMinHeight,
            contentTopPadding: contentTopPadding,
            parallaxIntensity: parallaxIntensity,
            pinsToTop: pinsToTop,
            showsIndicators: showsIndicators,
            background: background,
            headerOverlay: { scrollOffset in
                StretchyHeaderTitle(title: title, subtitle: subtitle, scrollOffset: scrollOffset, style: titleStyle)
            },
            content: content,
            footer: footer
        )
        builtInTitle = StretchyHeaderTitle(title: title, subtitle: subtitle, scrollOffset: 0, style: titleStyle)
    }
}

public extension StretchyHeaderScrollView where HeaderOverlay == StretchyHeaderTitle, Footer == EmptyView {
    init(
        title: String,
        subtitle: String = "",
        titleStyle: StretchyHeaderTitleStyle = StretchyHeaderTitleStyle(),
        headerHeight: CGFloat = StretchyHeaderDefaults.headerHeight,
        overlap: CGFloat = StretchyHeaderDefaults.overlap,
        cornerRadius: CGFloat = StretchyHeaderDefaults.cornerRadius,
        cardColor: Color = StretchyHeaderDefaults.cardColor,
        cardMinHeight: CGFloat = StretchyHeaderDefaults.cardMinHeight,
        contentTopPadding: CGFloat = StretchyHeaderDefaults.contentTopPadding,
        parallaxIntensity: CGFloat = StretchyHeaderDefaults.parallaxIntensity,
        pinsToTop: Bool = StretchyHeaderDefaults.pinsToTop,
        showsIndicators: Bool = StretchyHeaderDefaults.showsIndicators,
        @ViewBuilder background: () -> Background,
        @ViewBuilder content: () -> Content
    ) {
        self.init(
            title: title,
            subtitle: subtitle,
            titleStyle: titleStyle,
            headerHeight: headerHeight,
            overlap: overlap,
            cornerRadius: cornerRadius,
            cardColor: cardColor,
            cardMinHeight: cardMinHeight,
            contentTopPadding: contentTopPadding,
            parallaxIntensity: parallaxIntensity,
            pinsToTop: pinsToTop,
            showsIndicators: showsIndicators,
            background: background,
            content: content
        ) {
            EmptyView()
        }
    }
}

#Preview {
    StretchyHeaderScrollView(title: "Fly the future", subtitle: "Content slides over the header.") {
        LinearGradient(colors: [.blue, .teal], startPoint: .top, endPoint: .bottom)
    } content: {
        ForEach(0..<20) { index in
            Text("Row \(index)")
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
        }
    }
    .background(Color(.secondarySystemBackground))
}
