// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
private func picture(_ width: CGFloat, _ height: CGFloat) -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { context in
        UIColor.red.setFill()
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    }
}

@MainActor
private func components(_ color: UIColor, _ view: UIView) -> [Double] {
    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
    _ = color.resolvedColor(with: view.traitCollection).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    return [Double(red), Double(green), Double(blue), Double(alpha)]
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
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

@MainActor
func probe_SwiftUI_TabView_tree_drawn_images_dark(_ r: Recorder) {
    present(TabView {
        Tab { Color.clear } label: {
            Image(uiImage: picture(30, 20).withRenderingMode(.alwaysTemplate))
            Text("Template")
        }
        Tab { Color.clear } label: {
            Image(uiImage: picture(20, 26).withRenderingMode(.alwaysOriginal))
            Text("Original")
        }
    }.tint(Color(red: 0.6, green: 0.2, blue: 0.4)), style: .dark) { window in recordTree(r, "tree", window) }
}
