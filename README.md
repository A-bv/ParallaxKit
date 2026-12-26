# ParallaxKit

**Stretchy headers and parallax carousels for SwiftUI.**

[![CI](https://github.com/A-bv/ParallaxKit/actions/workflows/ci.yml/badge.svg)](https://github.com/A-bv/ParallaxKit/actions/workflows/ci.yml)
![Swift 5.9](https://img.shields.io/badge/Swift-5.9-F05138?logo=swift&logoColor=white)
![iOS 17+](https://img.shields.io/badge/iOS-17%2B-007AFF?logo=apple&logoColor=white)
![SPM](https://img.shields.io/badge/SPM-compatible-success)
[![License: MIT](https://img.shields.io/badge/License-MIT-lightgrey)](LICENSE)

<p align="center">
  <img src=".github/demo.gif" alt="A stretchy header, a card sliding over it, and a parallax carousel" width="240">
</p>

Three SwiftUI views with no dependencies.

## Install

In Xcode, **File ▸ Add Package Dependencies…** and paste:

```
https://github.com/A-bv/ParallaxKit
```

## Usage

```swift
import ParallaxKit

StretchyHeaderScrollView(title: "Explore the Alps") {
    Image("alps").resizable().scaledToFill()
} content: {
    ParallaxCarousel(trips) { trip in
        Image(trip.photo).resizable().scaledToFill()
    }
}
```

- **`StretchyHeaderScrollView`:** a header picture that stretches when you pull down, and a rounded card of content that slides over it.
- **`StretchyHeader`:** the header alone, for your own `ScrollView`.
- **`ParallaxCarousel`:** cards that snap into place, each with an image that shifts as you swipe.

A demo runs in the Xcode canvas: open `Package.swift`, then [`Previews.swift`](Sources/ParallaxKit/Previews.swift).

## Customization

```swift
StretchyHeaderScrollView(
    title: "Explore the Alps",
    titleStyle: StretchyHeaderTitleStyle(color: .yellow),   // fonts, color, spacing, padding and fade distance
    headerHeight: 320,   // default 400
    overlap: 30          // how far the card covers the header, default 50
) {
    Image("alps").resizable().scaledToFill()
} content: {
    ParallaxCarousel(trips, style: ParallaxCarouselStyle(
        cornerRadius: 24,       // default 15
        parallaxDistance: 60    // how far an image shifts, default 100
    )) { trip in
        Image(trip.photo).resizable().scaledToFill()
    }
    .frame(height: 320)   // default 260
}
```

A larger `overlap` needs a larger bottom padding in the title style, so the card does not cover the title.

## Behavior

- **Your own `ScrollView`:** `StretchyHeader` starts below the status bar unless the scroll view ignores the top safe area. `StretchyHeaderScrollView` does this itself.
  - e.g. `.ignoresSafeArea(edges: .top)`.
- **Title:** it fades out over the first 100 points of scroll, a distance the title style can change.

## Accessibility

Not reviewed against WCAG 2.1 AA.

- **Reduce Motion:** not followed yet.
- **Title contrast:** the title is white with no shade behind it, so its contrast depends on your picture.
- **Your content:** describing the pictures for VoiceOver is up to your app.

## Tests

```sh
xcodebuild test -scheme ParallaxKit -destination 'platform=iOS Simulator,name=iPhone 17'
```

The tests cover the formulas behind the header stretch, the title fade, the card size and the image shift, and where the overlay, the carousel and the title sit on screen.

## License

MIT. See [LICENSE](LICENSE).
