// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var show: ((Bool) -> Void)?
}

// A colored bar, and under it a menu labeled with a symbol Label while toggled on.
private struct Content: View {
    let journal: Journal
    @State private var shown = false

    var body: some View {
        VStack(spacing: 20) {
            Color.red.frame(width: 100, height: 50)
            if shown {
                Menu {
                    Button("One") {}
                } label: {
                    Label("More", systemImage: "star")
                }
            }
        }
        .onAppear { journal.show = { shown = $0 } }
    }
}

// Only views of these classes are recorded. A view of another class is left out, and what it
// holds counts as held by its nearest recorded ancestor.
private let publicClasses: Set<String> = [
    "UIView", "UIImageView", "UILabel", "UIButton", "UIScrollView", "UICollectionView", "UIVisualEffectView",
    "UINavigationBar", "UITabBar",
]

private struct Tree {
    var nodes: [String] = []
    var frames: [[Double]] = []
    var hidden: [Bool] = []
    var imageBounds: [[Double]] = []
    var imageFrames: [[Double]] = []
    var imageHidden: [Bool] = []
    var imageMissing: [Bool] = []
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.origin.x), Double(rect.origin.y), Double(rect.width), Double(rect.height)]
}

@MainActor
private func walk(_ view: UIView, _ depth: Int, _ window: UIWindow, _ tree: inout Tree) {
    let name = String(describing: type(of: view))
    var below = depth
    if publicClasses.contains(name) {
        let frame = numbers(view.convert(view.bounds, to: window))
        tree.nodes.append(String(depth) + " " + name)
        tree.frames.append(frame)
        tree.hidden.append(view.isHidden)
        if let imageView = view as? UIImageView {
            tree.imageBounds.append(numbers(imageView.bounds))
            tree.imageFrames.append(frame)
            tree.imageHidden.append(imageView.isHidden)
            tree.imageMissing.append(imageView.image == nil)
        }
        below += 1
    }
    for child in view.subviews { walk(child, below, window, &tree) }
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.03)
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

@MainActor
private func observe(_ r: Recorder, _ key: String, _ window: UIWindow) {
    var tree = Tree()
    for child in window.subviews { walk(child, 0, window, &tree) }
    r.record(key + "Orientation", window.windowScene?.effectiveGeometry.interfaceOrientation.rawValue ?? 0)
    r.record(key + "Nodes", tree.nodes)
    r.record(key + "Frames", tree.frames, as: tree.frames.isEmpty ? .value : .geometry)
    r.record(key + "Hidden", tree.hidden)
    r.record(key + "ImageBounds", tree.imageBounds, as: tree.imageBounds.isEmpty ? .value : .geometry)
    r.record(key + "ImageFrames", tree.imageFrames, as: tree.imageFrames.isEmpty ? .value : .geometry)
    r.record(key + "ImageHidden", tree.imageHidden)
    r.record(key + "ImageMissing", tree.imageMissing)
}

// Shows the content in a cover, turns the screen to landscape, and records the tree before the content
// is toggled on, with it on, and after it was toggled off again.
@MainActor
func probe_SwiftUI_Covers_cover_tree_landscape_menu(_ r: Recorder) {
    guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else {
        r.record("sceneAvailable", false)
        return
    }
    let journal = Journal()
    let root = Color.white.fullScreenCover(isPresented: .constant(true)) { Content(journal: journal) }
    let host = UIHostingController(rootView: root)
    let original = scene.keyWindow
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    let window = UIWindow(windowScene: scene)
    window.overrideUserInterfaceStyle = .light
    window.rootViewController = host
    window.makeKeyAndVisible()
    defer {
        journal.show?(false)
        settle(window)
        turn(window, to: .portrait, mask: .portrait)
        host.dismiss(animated: false)
        journal.show = nil
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    settle(window)
    turn(window, to: .landscapeRight, mask: .landscapeRight)
    for (key, shown) in [("before", false), ("shown", true), ("removed", false)] {
        journal.show?(shown)
        settle(window)
        r.record(key + "Presented", host.presentedViewController != nil)
        r.record(key + "StatusBarHidden", scene.statusBarManager?.isStatusBarHidden ?? false)
        observe(r, key, window)
    }
}
