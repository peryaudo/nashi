// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

// Rows of 50 points; 30 and 100 of them are both taller than the screen.
private struct Rows: View {
    let count: Int
    var body: some View {
        ForEach(0..<count, id: \.self) { _ in Color.red.frame(height: 50) }
    }
}

private struct Content: View {
    let count: Int
    var body: some View {
        List { Rows(count: count) }
    }
}

private struct Titled: View {
    let count: Int
    var mode: NavigationBarItem.TitleDisplayMode = .large
    var body: some View {
        NavigationStack {
            Content(count: count)
                .navigationTitle("Rows")
                .navigationBarTitleDisplayMode(mode)
        }
    }
}

private struct Tabbed<V: View>: View {
    @ViewBuilder let content: () -> V
    var body: some View {
        TabView {
            Tab("First", systemImage: "star") { content() }
            Tab("Second", systemImage: "heart") { Color.blue }
        }
    }
}

private struct Added: View {
    let count: Int
    let margin: CGFloat
    let inset: CGFloat
    var body: some View {
        Content(count: count)
            .contentMargins(.top, margin, for: .scrollContent)
            .safeAreaInset(edge: .top) { Color.green.frame(height: inset) }
    }
}

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

@MainActor
private func settle(_ window: UIWindow, _ time: Double) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: time)
    window.layoutIfNeeded()
}

private func values(_ rect: CGRect) -> [Double] {
    [Double(rect.origin.x), Double(rect.origin.y), Double(rect.width), Double(rect.height)]
}

private func values(_ insets: UIEdgeInsets) -> [Double] {
    [Double(insets.top), Double(insets.left), Double(insets.bottom), Double(insets.right)]
}

// The first scroll view under the root whose content is taller than it.
@MainActor
private func scroller(_ root: UIView) -> UIScrollView? {
    descendants(root).compactMap { $0 as? UIScrollView }.first { $0.contentSize.height > $0.bounds.height }
}

// The indicators are the subviews of the scroll view 3 points wide, in its own coordinates.
@MainActor
private func observe(_ r: Recorder, _ key: String, _ root: UIView) {
    guard let view = scroller(root) else {
        r.record(key + "Scroller", false)
        return
    }
    let marks = view.subviews.map { $0.frame }.filter { abs($0.width - 3) < 0.5 && $0.height >= 3 }
    let frames = marks.map { values($0) }
    r.record(key + "Indicator", frames, as: frames.isEmpty ? .value : .geometry)
    r.record(key + "Offset", [Double(view.contentOffset.x), Double(view.contentOffset.y)], as: .geometry)
    r.record(key + "Adjusted", values(view.adjustedContentInset), as: .geometry)
    r.record(key + "SafeArea", values(view.safeAreaInsets), as: .geometry)
    r.record(key + "InWindow", view.window != nil)
    r.record(key + "Frame", values(view.convert(view.bounds, to: nil)), as: .geometry)
    r.record(key + "Bounds", values(view.bounds), as: .geometry)
    r.record(key + "ContentSize", [Double(view.contentSize.width), Double(view.contentSize.height)], as: .geometry)
}

// Observes a middle offset and then the end of the content.
@MainActor
private func scrolled(_ r: Recorder, _ key: String, _ window: UIWindow, _ root: UIView) {
    guard let view = scroller(root) else { return }
    let top = -view.adjustedContentInset.top
    let end = max(view.contentSize.height + view.adjustedContentInset.bottom - view.bounds.height, top)
    view.setContentOffset(CGPoint(x: view.contentOffset.x, y: ((top + end) / 2).rounded()), animated: false)
    settle(window, 0.03)
    observe(r, key + "Middle", root)
    view.setContentOffset(CGPoint(x: view.contentOffset.x, y: end), animated: false)
    settle(window, 0.03)
    observe(r, key + "End", root)
}

// Asks for the orientation and waits until the screen stands so. The host supports every one.
@MainActor
private func turn(_ window: UIWindow, to orientation: UIInterfaceOrientation,
                  mask: UIInterfaceOrientationMask) {
    guard let scene = window.windowScene else { return }
    scene.requestGeometryUpdate(UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: mask)) { _ in }
    ProbeRunLoop.run(until: { scene.effectiveGeometry.interfaceOrientation == orientation }, timeout: 0.35)
    settle(window, 0.12)
}

@MainActor
private func stand(_ r: Recorder, _ key: String, _ window: UIWindow) {
    r.record(key + "Orientation", window.windowScene?.effectiveGeometry.interfaceOrientation.rawValue ?? 0)
    r.record(key + "Window", values(window.bounds), as: .geometry)
}

// Shows the view in a window of its own, without animations, and restores the previous key window.
@MainActor
private func mounted<V: View>(_ r: Recorder, _ view: V, _ use: (UIWindow, UIView) -> Void) {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    guard let scene = scenes.first else {
        r.record("sceneAvailable", false)
        return
    }
    let host = UIHostingController(rootView: view)
    let original = scene.keyWindow
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    let window = UIWindow(windowScene: scene)
    window.rootViewController = host
    window.makeKeyAndVisible()
    defer {
        host.dismiss(animated: false)
        if let scene = window.windowScene, scene.effectiveGeometry.interfaceOrientation != .portrait {
            turn(window, to: .portrait, mask: .portrait)
        }
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    settle(window, 0.12)
    use(window, host.view)
}

@MainActor
func probe_SwiftUI_List_indicator_turn_back(_ r: Recorder) {
    for count in [30, 100] {
        mounted(r, Tabbed { Added(count: count, margin: 24, inset: 40) }) { window, root in
            stand(r, "added\(count)" + "Before", window)
            observe(r, "added\(count)" + "Before", root)
            turn(window, to: .landscapeRight, mask: .landscapeRight)
            stand(r, "added\(count)" + "Turned", window)
            observe(r, "added\(count)" + "Turned", root)
            turn(window, to: .portrait, mask: .portrait)
            stand(r, "added\(count)" + "Back", window)
            observe(r, "added\(count)" + "Back", root)
        }
        mounted(r, Titled(count: count)) { window, root in
            stand(r, "titled\(count)" + "Before", window)
            observe(r, "titled\(count)" + "Before", root)
            turn(window, to: .landscapeRight, mask: .landscapeRight)
            stand(r, "titled\(count)" + "Turned", window)
            observe(r, "titled\(count)" + "Turned", root)
            turn(window, to: .portrait, mask: .portrait)
            stand(r, "titled\(count)" + "Back", window)
            observe(r, "titled\(count)" + "Back", root)
        }
    }
}
