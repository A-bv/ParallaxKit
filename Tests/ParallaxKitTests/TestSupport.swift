import SwiftUI
import UIKit

/// Remembers where views end up on screen.
final class FrameRecorder {
    private var frames: [String: CGRect] = [:]

    func record(_ frame: CGRect, for name: String) {
        frames[name] = frame
    }

    func frame(of name: String) -> CGRect {
        frames[name] ?? .null
    }
}

extension View {
    func recordFrame(_ name: String, in recorder: FrameRecorder) -> some View {
        background {
            GeometryReader { geometry in
                let _ = recorder.record(geometry.frame(in: .global), for: name)
                Color.clear
            }
        }
    }
}

extension View {
    /// The public Reduce Motion value is read-only, so tests set the one behind it.
    func reduceMotion(_ isOn: Bool) -> some View {
        environment(\._accessibilityReduceMotion, isOn)
    }
}

/// SwiftUI describes its views to VoiceOver only while an accessibility tool is running, and iOS has no
/// public way to say one is, so tests turn on the switch that UI tests use.
private func setAccessibilityAutomation(_ isOn: Bool) {
    typealias Setter = @convention(c) (Int32) -> Void
    guard let library = dlopen("/usr/lib/libAccessibility.dylib", RTLD_NOW),
          let symbol = dlsym(library, "_AXSSetAutomationEnabled") else { return }
    unsafeBitCast(symbol, to: Setter.self)(isOn ? 1 : 0)
}

/// Lays a view out in a window, so a test can read real positions and move the scroll view.
@MainActor
final class HostedView {
    private let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
    private let host: UIViewController

    init(_ content: some View) {
        host = UIHostingController(rootView: content)
        window.rootViewController = host
        window.makeKeyAndVisible()
        settle()
    }

    func pullDown(by distance: CGFloat) {
        scrollView(in: host.view)?.contentOffset.y -= distance
        settle()
    }

    func scrollUp(by distance: CGFloat) {
        scrollView(in: host.view)?.contentOffset.y += distance
        settle()
    }

    func swipe(by distance: CGFloat) {
        scrollView(in: host.view)?.contentOffset.x += distance
        settle()
    }

    /// What VoiceOver can read, in order.
    func accessibilityElements() -> [NSObject] {
        setAccessibilityAutomation(true)
        defer { setAccessibilityAutomation(false) }
        settle()
        return accessibilityElements(in: host.view)
    }

    private func accessibilityElements(in object: NSObject) -> [NSObject] {
        if object.isAccessibilityElement {
            return [object]
        }
        let children = object.accessibilityElements as? [NSObject] ?? (object as? UIView)?.subviews ?? []
        return children.flatMap { accessibilityElements(in: $0) }
    }

    private func settle() {
        host.view.setNeedsLayout()
        host.view.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.3))
    }

    private func scrollView(in view: UIView) -> UIScrollView? {
        if let scrollView = view as? UIScrollView {
            return scrollView
        }
        return view.subviews.lazy.compactMap { self.scrollView(in: $0) }.first
    }
}
