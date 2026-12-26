// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import Observation
import ProbeKit

@Observable
private final class Model {
    var long = 8
    var short = 2
    var step = 0
    var shown = false
    @ObservationIgnored var command: ((ScrollViewProxy) -> Void)?
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

// Every scroll view under the window, from top to bottom and then from the leading edge.
@MainActor
private func scrollViews(_ view: UIView) -> [UIScrollView] {
    let found = descendants(view).compactMap { $0 as? UIScrollView }
    let placed = found.enumerated().map { entry in
        (entry.offset, entry.element, entry.element.convert(entry.element.bounds, to: nil))
    }
    return placed.sorted { a, b in
        (a.2.minY.rounded(), a.2.minX.rounded(), a.0) < (b.2.minY.rounded(), b.2.minX.rounded(), b.0)
    }.map { $0.1 }
}

// The class name of a view of one of these documented classes, and nothing for any other view.
@MainActor
private func publicName(_ view: UIView) -> String? {
    let documented: Set<String> = [
        "UIWindow", "UIView", "UIScrollView", "UICollectionView", "UICollectionViewCell",
        "UILabel", "UIImageView", "UIControl", "UIVisualEffectView", "UITableView"
    ]
    let name = String(describing: type(of: view))
    return documented.contains(name) ? name : nil
}

private struct Found {
    var names: [String] = []
    var frames: [[Double]] = []
    var alphas: [Double] = []
    var above: [Double] = []
    var hidden: [Bool] = []
}

// The views of a public class, each with its own alpha and the product of the alphas above it.
@MainActor
private func collect(_ view: UIView, _ above: CGFloat, _ concealed: Bool, _ found: inout Found) {
    let isConcealed = concealed || view.isHidden
    if let name = publicName(view) {
        found.names.append(name)
        found.frames.append(numbers(view.convert(view.bounds, to: nil)))
        found.alphas.append(Double(view.alpha))
        found.above.append(Double(above))
        found.hidden.append(isConcealed)
    }
    for child in view.subviews { collect(child, above * view.alpha, isConcealed, &found) }
}

@MainActor
private func capture(_ r: Recorder, _ phase: String, _ window: UIWindow) {
    r.snapshotCurrent(phase + "Tree", window)
    var found = Found()
    collect(window, 1, false, &found)
    r.record(phase + "PublicClasses", found.names)
    r.record(phase + "PublicFrames", found.frames, as: .geometry)
    r.record(phase + "PublicAlphas", found.alphas)
    r.record(phase + "PublicAlphasAbove", found.above)
    r.record(phase + "PublicHidden", found.hidden)
    let scrolls = scrollViews(window)
    r.record(phase + "ScrollCount", scrolls.count)
    for (index, scroll) in scrolls.enumerated() {
        let key = phase + "Scroll\(index)"
        r.record(key + "Frame", numbers(scroll.convert(scroll.bounds, to: nil)), as: .geometry)
        r.record(key + "Offset", [Double(scroll.contentOffset.x), Double(scroll.contentOffset.y)], as: .geometry)
        r.record(key + "ContentSize", [Double(scroll.contentSize.width), Double(scroll.contentSize.height)], as: .geometry)
        let children = scroll.subviews
        r.record(key + "ChildFrames", children.map { numbers($0.frame) }, as: children.isEmpty ? .value : .geometry)
        r.record(key + "ChildAlphas", children.map { Double($0.alpha) })
        r.record(key + "ChildHidden", children.map { $0.isHidden })
    }
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
}

// Shows the root in a full-screen window of its own, without animations, and restores the previous key window.
@MainActor
private func mounted<Root: View>(_ root: Root, _ use: (UIWindow) -> Void) {
    let host = UIHostingController(rootView: root)
    let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle(window)
    use(window)
}

@MainActor
private func place(_ window: UIWindow, _ point: (UIScrollView, CGSize) -> CGPoint) {
    for scroll in scrollViews(window) {
        let inset = scroll.adjustedContentInset
        let range = CGSize(
            width: scroll.contentSize.width + inset.left + inset.right - scroll.bounds.width,
            height: scroll.contentSize.height + inset.top + inset.bottom - scroll.bounds.height
        )
        let target = point(scroll, range)
        scroll.setContentOffset(CGPoint(x: target.x - inset.left, y: target.y - inset.top), animated: false)
    }
    settle(window)
}

private struct Strip: View {
    let count: Int

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 0) {
                ForEach(0..<count, id: \.self) { _ in Color.red.frame(width: 100, height: 44) }
            }
        }
        .frame(width: 300, height: 44)
    }
}

private struct Screen: View {
    let model: Model

    var body: some View {
        VStack(spacing: 40) {
            Strip(count: model.long)
            Strip(count: model.short)
        }
    }
}

@MainActor
func probe_SwiftUI_ScrollContainers_across_tree_long_and_short(_ r: Recorder) {
    let model = Model()
    mounted(Screen(model: model)) { window in
        capture(r, "rest", window)
        place(window) { _, range in CGPoint(x: range.width > 0 ? range.width / 2 : 30, y: 0) }
        capture(r, "middle", window)
        place(window) { _, range in CGPoint(x: max(range.width, 0), y: 0) }
        capture(r, "end", window)
        place(window) { _, _ in CGPoint.zero }
        capture(r, "back", window)
        model.long = 2
        model.short = 5
        settle(window)
        capture(r, "changed", window)
    }
}
