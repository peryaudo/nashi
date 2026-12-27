// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

// Rows whose heights differ and are not whole points: colors, and texts of one to three lines.
private struct Content: View {
    let count: Int
    var body: some View {
        List {
            ForEach(0..<count, id: \.self) { index in
                if index % 2 == 0 {
                    Color.red.frame(height: 44 + CGFloat(index % 5) * 13 + 1.0 / 3.0)
                } else {
                    Text(String(repeating: "一行の長さを超える例の文章。", count: 1 + index % 3))
                        .font(.custom("BIZUDGothic-Regular", fixedSize: 15))
                }
            }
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

// The row views are the scroll view's direct subviews wider than an indicator that have subviews.
// Their frames are in the list's content coordinates, listed from the top.
@MainActor
private func cells(_ r: Recorder, _ key: String, _ root: UIView) {
    guard let view = scroller(root) else { return }
    let frames = view.subviews
        .filter { $0.bounds.width > 3.5 && !$0.subviews.isEmpty && !$0.isHidden }
        .map { values($0.frame) }
        .sorted { ($0[1], $0[0], $0[3]) < ($1[1], $1[0], $1[3]) }
    r.record(key + "Cells", frames, as: frames.isEmpty ? .value : .geometry)
}

@MainActor
func probe_SwiftUI_List_indicator_variable_rows_turn_back(_ r: Recorder) {
    mounted(r, Tabbed { Added(count: 17, margin: 16, inset: 52) }) { window, root in
        stand(r, "before", window)
        observe(r, "before", root)
        cells(r, "before", root)
        turn(window, to: .landscapeRight, mask: .landscapeRight)
        stand(r, "turned", window)
        observe(r, "turned", root)
        guard let scene = window.windowScene else { return }
        scene.requestGeometryUpdate(UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: .portrait)) { _ in }
        ProbeRunLoop.run(until: { scene.effectiveGeometry.interfaceOrientation == .portrait }, timeout: 0.35)
        // Read as soon as the screen stands upright, and again once it has settled.
        window.layoutIfNeeded()
        stand(r, "back", window)
        observe(r, "back", root)
        cells(r, "back", root)
        settle(window, 0.12)
        observe(r, "settled", root)
        cells(r, "settled", root)
    }
}
