// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var open: (() -> Void)?
    var close: (() -> Void)?
}

private struct Owner: View {
    let journal: Journal
    @State private var shown = false

    var body: some View {
        TabView {
            Tab("First", systemImage: "star") {
                List(0..<30, id: \.self) { _ in Color.red.frame(height: 50) }
            }
            Tab("Second", systemImage: "heart") { Color.blue }
        }
        .onAppear {
            journal.open = { shown = true }
            journal.close = { shown = false }
        }
        .fullScreenCover(isPresented: $shown) { Color.green }
    }
}

// Only views of these classes are recorded. A view of another class is left out, and what it
// holds counts as held by its nearest recorded ancestor.
private let publicClasses: Set<String> = [
    "UIView", "UIImageView", "UILabel", "UIScrollView", "UICollectionView", "UIVisualEffectView", "UITabBar",
]

private struct Tree {
    var nodes: [String] = []
    var frames: [[Double]] = []
    var alphas: [Double] = []
    var hidden: [Bool] = []
    // The indicators of the list: the subviews of a scroll view 3 points wide or high, of any class.
    var indicatorFrames: [[Double]] = []
    var indicatorAlphas: [Double] = []
    var indicatorHidden: [Bool] = []
}

@MainActor
private func values(_ view: UIView, _ window: UIWindow) -> [Double] {
    let rect = view.convert(view.bounds, to: window)
    return [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func walk(_ view: UIView, _ depth: Int, _ window: UIWindow, _ tree: inout Tree) {
    if view is UIScrollView {
        for child in view.subviews where abs(child.bounds.width - 3) < 0.5 || abs(child.bounds.height - 3) < 0.5 {
            tree.indicatorFrames.append(values(child, window))
            tree.indicatorAlphas.append(Double(child.alpha))
            tree.indicatorHidden.append(child.isHidden)
        }
    }
    // The rows are the list's subject: a cell is left out with all it holds.
    let name = String(describing: type(of: view))
    if name.hasSuffix("Cell") { return }
    var below = depth
    if publicClasses.contains(name) {
        tree.nodes.append(String(depth) + " " + name)
        tree.frames.append(values(view, window))
        tree.alphas.append(Double(view.alpha))
        tree.hidden.append(view.isHidden)
        below += 1
    }
    for child in view.subviews { walk(child, below, window, &tree) }
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
    window.layoutIfNeeded()
}

// Asks for the orientation and waits until the screen stands so. The host supports every one.
@MainActor
private func turn(_ window: UIWindow, to orientation: UIInterfaceOrientation,
                  mask: UIInterfaceOrientationMask) {
    guard let scene = window.windowScene else { return }
    scene.requestGeometryUpdate(UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: mask)) { _ in }
    ProbeRunLoop.run(until: { scene.effectiveGeometry.interfaceOrientation == orientation }, timeout: 0.35)
    settle(window)
}

// Nodes are in the order of the window's tree, each with its depth among recorded views.
@MainActor
private func observe(_ r: Recorder, _ key: String, _ window: UIWindow) {
    var tree = Tree()
    for child in window.subviews { walk(child, 0, window, &tree) }
    r.record(key + "Orientation", window.windowScene?.effectiveGeometry.interfaceOrientation.rawValue ?? 0)
    r.record(key + "Presented", window.rootViewController?.presentedViewController != nil)
    r.record(key + "Nodes", tree.nodes)
    r.record(key + "Frames", tree.frames, as: tree.frames.isEmpty ? .value : .geometry)
    r.record(key + "Alphas", tree.alphas)
    r.record(key + "Hidden", tree.hidden)
    r.record(key + "IndicatorFrames", tree.indicatorFrames,
             as: tree.indicatorFrames.isEmpty ? .value : .geometry)
    r.record(key + "IndicatorAlphas", tree.indicatorAlphas)
    r.record(key + "IndicatorHidden", tree.indicatorHidden)
}

@MainActor
func probe_SwiftUI_List_cover_turn_tree(_ r: Recorder) {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    guard let scene = scenes.first else {
        r.record("sceneAvailable", false)
        return
    }
    let journal = Journal()
    let host = UIHostingController(rootView: Owner(journal: journal))
    let original = scene.keyWindow
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    let window = UIWindow(windowScene: scene)
    window.overrideUserInterfaceStyle = .light
    window.rootViewController = host
    window.makeKeyAndVisible()
    defer {
        host.dismiss(animated: false)
        if scene.effectiveGeometry.interfaceOrientation != .portrait {
            turn(window, to: .portrait, mask: .portrait)
        }
        journal.open = nil
        journal.close = nil
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    settle(window)
    observe(r, "before", window)
    journal.open?()
    settle(window)
    observe(r, "covered", window)
    turn(window, to: .landscapeRight, mask: .landscapeRight)
    observe(r, "turned", window)
    turn(window, to: .portrait, mask: .portrait)
    observe(r, "back", window)
    journal.close?()
    settle(window)
    observe(r, "after", window)
}
