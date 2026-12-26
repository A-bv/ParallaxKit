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
