// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
private func components(_ color: UIColor, _ view: UIView) -> [Double] {
    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
    _ = color.resolvedColor(with: view.traitCollection).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    return [Double(red), Double(green), Double(blue), Double(alpha)]
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.06)
    window.layoutIfNeeded()
}

// Shows the root in a key window with animations off, and restores the state.
@MainActor
private func present<V: View>(_ root: V, style: UIUserInterfaceStyle = .light,
                              prepare: (UIWindow) -> Void = { _ in },
                              _ use: (UIWindow) -> Void) {
    let controller = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US")))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = style
    prepare(window)
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    settle(window)
    use(window)
}

// Only views of these classes are recorded. A view of another class is left out, and what it
// holds counts as held by its nearest recorded ancestor.
private let publicClasses: Set<String> = [
    "UIView", "UIImageView", "UILabel", "UIButton", "UIControl", "UIScrollView", "UITableView",
    "UICollectionView", "UIStackView", "UIVisualEffectView", "UITabBar", "UINavigationBar",
    "UIToolbar", "UITextField", "UISearchBar",
]

private struct Tree {
    var nodes: [String] = []
    var frames: [[Double]] = []
    var alphas: [Double] = []
    var hidden: [Bool] = []
    var radii: [Double] = []
    var backgrounds: [String: [Double]] = [:]
    var tints: [String: [Double]] = [:]
    var texts: [String: String] = [:]
}

@MainActor
private func walk(_ view: UIView, _ depth: Int, _ window: UIWindow, _ tree: inout Tree) {
    // Rows are the list's subject, not the bar's: a cell is left out with all it holds.
    let name = String(describing: type(of: view))
    if name.hasSuffix("Cell") { return }
    var below = depth
    if publicClasses.contains(name) {
        let rect = view.convert(view.bounds, to: window)
        tree.nodes.append(String(depth) + " " + name)
        tree.frames.append([Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)])
        tree.alphas.append(Double(view.alpha))
        tree.hidden.append(view.isHidden)
        let index = String(tree.nodes.count - 1)
        tree.radii.append(Double(view.layer.cornerRadius))
        if let color = view.backgroundColor { tree.backgrounds[index] = components(color, view) }
        if let color = view.tintColor { tree.tints[index] = components(color, view) }
        if let label = view as? UILabel { tree.texts[index] = label.text ?? "" }
        below += 1
    }
    for child in view.subviews { walk(child, below, window, &tree) }
}

// Nodes are in the order of the window's tree, each with its depth among recorded views.
@MainActor
private func recordTree(_ r: Recorder, _ key: String, _ window: UIWindow) {
    var tree = Tree()
    for child in window.subviews { walk(child, 0, window, &tree) }
    r.record(key + "Nodes", tree.nodes)
    r.record(key + "Frames", tree.frames, as: tree.frames.isEmpty ? .value : .geometry)
    r.record(key + "Alphas", tree.alphas)
    r.record(key + "Hidden", tree.hidden)
    // A radius that is no number is written as "NaN".
    r.record(key + "CornerRadii", tree.radii)
    r.record(key + "BackgroundNodes", tree.backgrounds.keys.sorted())
    if !tree.backgrounds.isEmpty { r.record(key + "Backgrounds", tree.backgrounds, as: .color) }
    if !tree.tints.isEmpty { r.record(key + "Tints", tree.tints, as: .color) }
    r.record(key + "Texts", tree.texts)
}

// The selected tab holds a NavigationStack whose toolbar has no item, a text item or a symbol item.
private struct Stacked: View {
    let item: String
    var body: some View {
        TabView {
            Tab("First", systemImage: "star") {
                NavigationStack {
                    Color.clear
                        .navigationTitle("Title")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            if item == "text" {
                                ToolbarItem(placement: .topBarTrailing) { Button("Edit") {} }
                            }
                            if item == "symbol" {
                                ToolbarItem(placement: .topBarTrailing) {
                                    Button {} label: { Image(systemName: "gearshape") }
                                }
                            }
                        }
                }
            }
            Tab("Second", systemImage: "heart") { Color.clear }
        }
    }
}

// Asks for the orientation and waits until the screen stands so.
@MainActor
private func turn(_ mask: UIInterfaceOrientationMask, to orientation: UIInterfaceOrientation) {
    let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
    scene?.requestGeometryUpdate(UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: mask)) { _ in }
    ProbeRunLoop.run(until: { scene?.effectiveGeometry.interfaceOrientation == orientation }, timeout: 0.35)
}

@MainActor
private func record(_ r: Recorder) {
    for item in ["empty", "text", "symbol"] {
        present(Stacked(item: item)) { window in
            r.record(item + "VerticalSizeClass",
                     window.rootViewController?.view.traitCollection.verticalSizeClass.rawValue)
            r.record(item + "Window", [Double(window.bounds.width), Double(window.bounds.height)], as: .geometry)
            recordTree(r, item, window)
        }
    }
}

@MainActor
func probe_SwiftUI_TabView_tree_toolbar_items_compact_height(_ r: Recorder) {
    turn(.landscapeRight, to: .landscapeRight)
    defer { turn(.portrait, to: .portrait) }
    record(r)
}
