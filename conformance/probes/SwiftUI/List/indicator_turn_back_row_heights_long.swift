// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

// What the rows report while they are built and laid out, taken at each sample.
private final class Journal: @unchecked Sendable {
    var built: Set<Int> = []
    var sized: [Int: Double] = [:]
}

private func rounded(_ value: CGFloat) -> Double {
    (Double(value) * 1_000_000).rounded() / 1_000_000
}

// Notes the row whose content is built, and the height its content is given when laid out.
private struct Noting<V: View>: View {
    let row: Int
    let journal: Journal
    let content: V

    var body: some View {
        let _ = journal.built.insert(row)
        content.background(GeometryReader { proxy in
            let _ = journal.sized[row] = rounded(proxy.size.height)
            Color.clear
        })
    }
}

// Rows whose heights differ and are not whole points: colors, and texts of one to three lines.
private struct Content: View {
    let count: Int
    let journal: Journal
    var body: some View {
        List {
            ForEach(0..<count, id: \.self) { index in
                if index % 2 == 0 {
                    Noting(row: index, journal: journal,
                           content: Color.red.frame(height: 44 + CGFloat(index % 5) * 13 + 1.0 / 3.0))
                } else {
                    Noting(row: index, journal: journal,
                           content: Text(String(repeating: "一行の長さを超える例の文章。", count: 1 + index % 3))
                        .font(.custom("BIZUDGothic-Regular", fixedSize: 15)))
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
    let journal: Journal
    var body: some View {
        Content(count: count, journal: journal)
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

// The rows built and the content heights laid out since the sample before, as [row, height].
@MainActor
private func rows(_ r: Recorder, _ key: String, _ journal: Journal) {
    r.record(key + "Built", journal.built.sorted())
    let sized = journal.sized.keys.sorted().map { [Double($0), journal.sized[$0] ?? 0] }
    r.record(key + "Sized", sized, as: sized.isEmpty ? .value : .geometry)
    journal.built = []
    journal.sized = [:]
}

@MainActor
private func sample(_ r: Recorder, _ key: String, _ root: UIView, _ journal: Journal) {
    observe(r, key, root)
    cells(r, key, root)
    rows(r, key, journal)
}

// Whether the screen stands upright and the indicator has been placed for the upright width.
@MainActor
private func indicatorSizedUpright(_ root: UIView) -> Bool {
    guard let view = scroller(root), view.bounds.width < view.bounds.height else { return false }
    let trailing: CGFloat = view.bounds.width - 3
    let frames: [CGRect] = view.subviews.map { $0.frame }
    return frames.contains { (frame: CGRect) -> Bool in
        guard abs(frame.width - 3) < 0.5, frame.height >= 3 else { return false }
        return abs(frame.maxX - trailing) < 1
    }
}

// The indicator with the list at its bottom offset and at its top offset, each beside the scroll
// view's geometry at that moment. The list is left at its top, where it was.
@MainActor
private func ends(_ r: Recorder, _ key: String, _ window: UIWindow, _ root: UIView) {
    guard let view = scroller(root) else { return }
    let end = view.contentSize.height + view.adjustedContentInset.bottom - view.bounds.height
    view.contentOffset = CGPoint(x: 0, y: end)
    window.layoutIfNeeded()
    observe(r, key + "Bottom", root)
    r.record(key + "BottomIndicatorInsets", values(view.verticalScrollIndicatorInsets), as: .geometry)
    view.contentOffset = CGPoint(x: 0, y: -view.adjustedContentInset.top)
    window.layoutIfNeeded()
    observe(r, key + "Top", root)
    r.record(key + "TopIndicatorInsets", values(view.verticalScrollIndicatorInsets), as: .geometry)
}

@MainActor
func probe_SwiftUI_List_indicator_turn_back_row_heights_long(_ r: Recorder) {
    let journal = Journal()
    mounted(r, Tabbed { Added(count: 93, margin: 16, inset: 100, journal: journal) }) { window, root in
        // The rows start from what the list shows when first mounted.
        stand(r, "before", window)
        sample(r, "before", root, journal)
        turn(window, to: .landscapeRight, mask: .landscapeRight)
        stand(r, "turned", window)
        sample(r, "turned", root, journal)
        guard let scene = window.windowScene else { return }
        scene.requestGeometryUpdate(UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: .portrait)) { _ in }
        // Read at the first pass of the run loop that finds the indicator placed for the upright
        // screen, without asking for a layout, and again once it has settled.
        var found = false
        ProbeRunLoop.run(until: {
            guard indicatorSizedUpright(root) else { return false }
            found = true
            sample(r, "first", root, journal)
            return true
        }, timeout: 0.35)
        r.record("firstFound", found)
        // Without a turn of the run loop since the first sample. What the scrolls measure stays
        // measured, so the samples at rest follow them.
        ends(r, "first", window, root)
        settle(window, 0.12)
        stand(r, "rest", window)
        sample(r, "rest", root, journal)
        ends(r, "rest", window, root)
    }
}
