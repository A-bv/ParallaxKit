import SwiftUI

/// The values the header initializers share when a caller gives none.
@usableFromInline
enum StretchyHeaderDefaults {
    @usableFromInline static let headerHeight: CGFloat = 400
    @usableFromInline static let overlap: CGFloat = 50
    @usableFromInline static let cornerRadius: CGFloat = 34
    @usableFromInline static let cardColor = Color(.systemBackground)
    @usableFromInline static let cardMinHeight: CGFloat = 0
    @usableFromInline static let contentTopPadding: CGFloat = 34
    @usableFromInline static let parallaxIntensity: CGFloat = 0.5
    @usableFromInline static let pinsToTop = true
    @usableFromInline static let showsIndicators = true
}
