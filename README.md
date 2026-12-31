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

To put text on the cards, add an `overlay`:

```swift
ParallaxCarousel(trips) { trip in
    Image(trip.photo).resizable().scaledToFill()
} overlay: { trip in
    Text(trip.name).font(.headline).foregroundStyle(.white)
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
        maxCardWidth: 350,      // so cards don't stretch on a wide screen, default no limit
        cornerRadius: 24,       // default 15
        parallaxDistance: 60    // how far an image shifts, default 100
    )) { trip in
        Image(trip.photo).resizable().scaledToFill()
    }
    .frame(height: 320)   // default 260
}
```

There are more options, e.g. a footer, the color of the card or the strength of the parallax: see [`StretchyHeaderScrollView`](Sources/ParallaxKit/StretchyHeaderScrollView.swift) and [`ParallaxCarouselStyle`](Sources/ParallaxKit/ParallaxCarouselStyle.swift).

A larger `overlap` needs a larger bottom padding in the title style, so the card does not cover the title.

## Behavior

- **Your own `ScrollView`:** add `.ignoresSafeArea(edges: .top)` to it, or `StretchyHeader` starts below the status bar.
- **Reduce Motion:** when this iPhone setting is on, only the stretch and the title's fade stay, since they follow the user's finger.
- **Keyboard:** the carousel only scrolls to a card that the keyboard can stop on. Give each card a button, or add `.accessibilityRespondsToUserInteraction()` to its text.

## Accessibility

Meets every [WCAG 2.1 AA](https://www.w3.org/WAI/WCAG21/quickref/) criterion, self-assessed on December 29, 2026.

## Architecture

The code has two parts, and each works without the other:

- **Header:** stretches its picture when the user pulls down, and moves it slower than the page when the user scrolls up.
- **Carousel:** shifts the picture inside each card as the user swipes.

Every effect is worked out from the scroll position, so your app has no state to keep.

By default, no gap shows around a moving picture. On a card, the picture is wider than the card on both sides. In the header, it grows by the distance the user pulls.

## Tests

```sh
xcodebuild test -scheme ParallaxKit -destination 'platform=iOS Simulator,name=iPhone 17'
```

The tests cover the size and position of each effect, Reduce Motion, and the title as a heading for VoiceOver.

## License

MIT. See [LICENSE](LICENSE).
