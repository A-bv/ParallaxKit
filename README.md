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

**Grade: 2/3.** Every WCAG 2.1 AA criterion reviewed on December 27, 2026, two still open.

- **Works:** Reduce Motion, and moving through the carousel with a keyboard when each card has a button.
- **To fix:** a keyboard skips the cards without a button, and a long header title is cut at the largest text size. In version 2.1.1, VoiceOver may read all the card names first, then all the details; the next version fixes it.
- **Up to your app:** describing the pictures for VoiceOver, and choosing ones that keep the white title readable.

## Architecture

The code has two parts, and each works without the other:

- **Header** stretches its picture when the user pulls down, and by default moves it slower than the page when the user scrolls up.
  - e.g. `StretchyHeader`, which `StretchyHeaderScrollView` combines with a rounded card.
- **Carousel** shows cards side by side, and shifts each card's picture as the user swipes.
  - e.g. `ParallaxCarousel` builds one `ParallaxCard` per item.

Design choices:

- **No stored state:** each effect is computed from the scroll position, so there is no value to keep in step with the scroll.
  - e.g. a `GeometryReader` reads the position in the scroll view.
- **Stretch:** the picture grows by the distance pulled and, by default, moves up by as much, so it fills the gap above the page.
- **Parallax:** as the page scrolls up, the picture is pushed back down by a share of that distance, half by default.
- **Overlay:** the header gives its scroll position to the view drawn over the picture, so that view can react to the scroll.
  - e.g. `StretchyHeaderTitle` fades out.
- **Content card:** in `StretchyHeaderScrollView`, a spacer with a negative length pulls the rounded card up over the header.
- **Snapping:** `scrollTargetBehavior(.viewAligned)` stops the carousel on a card.
- **Picture shift:** each picture is wider than its card, on both sides, by the largest shift, so it fills the card at every position.
- **Scale:** by default, `scrollTransition` shrinks the cards entering or leaving the visible area.
- **Reduce Motion:** with this system setting on, the parallax, the picture shift and the scale are off. The stretch stays, because it only follows the user's pull.

## Tests

```sh
xcodebuild test -scheme ParallaxKit -destination 'platform=iOS Simulator,name=iPhone 17'
```

The tests cover the formulas behind the header stretch, the title fade, the card size and the image shift, where the overlay, the carousel and the title sit on screen, the effect of Reduce Motion, and the title being a heading for VoiceOver.

## License

MIT. See [LICENSE](LICENSE).
