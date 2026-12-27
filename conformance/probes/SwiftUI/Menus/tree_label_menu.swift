// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit
import CoreText

@MainActor
private func withFace(_ r: Recorder, _ observe: () -> Void) {
    let name = "BIZUDGothic-Regular"
    let manager = FileManager.default
    var url = Bundle.main.url(forResource: name, withExtension: "ttf")
    if url == nil {
        var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + name + ".ttf")
            if manager.fileExists(atPath: candidate.path) { url = candidate; break }
            let parent = directory.deletingLastPathComponent()
            if parent == directory { break }
            directory = parent
        }
    }
    guard let url else { r.record("testFontAvailable", false); return }
    let registered = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    defer {
        #if canImport(Darwin)
        if registered { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
        #endif
    }
    guard UIFont(name: name, size: 20)?.fontName == name else {
        r.record("testFontAvailable", false); return
    }
    r.record("testFontAvailable", true)
    observe()
}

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
}

@MainActor
private func walk(_ view: UIView, _ depth: Int, _ window: UIWindow, _ skipsCells: Bool,
                  _ tree: inout Tree) {
    // A menu in a list row stands in a cell, so only the other containers leave cells out.
    let name = String(describing: type(of: view))
    if skipsCells && name.hasSuffix("Cell") { return }
    var below = depth
    if publicClasses.contains(name) {
        let rect = view.convert(view.bounds, to: window)
        tree.nodes.append(String(depth) + " " + name)
        tree.frames.append([Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)])
        tree.alphas.append(Double(view.alpha))
        tree.hidden.append(view.isHidden)
        below += 1
    }
    for child in view.subviews { walk(child, below, window, skipsCells, &tree) }
}

// Nodes are in the order of the window's tree, each with its depth among recorded views.
@MainActor
private func recordTree(_ r: Recorder, _ key: String, _ window: UIWindow, skipsCells: Bool = true) {
    var tree = Tree()
    for child in window.subviews { walk(child, 0, window, skipsCells, &tree) }
    r.record(key + "Nodes", tree.nodes)
    r.record(key + "Frames", tree.frames, as: tree.frames.isEmpty ? .value : .geometry)
    r.record(key + "Alphas", tree.alphas)
    r.record(key + "Hidden", tree.hidden)
}

@MainActor
func probe_SwiftUI_Menus_tree_label_menu(_ r: Recorder) {
    withFace(r) {
        let menu = Menu {
            Button("A") {}
        } label: {
            Label {
                Text("Choose")
            } icon: {
                Image(uiImage: picture(24, 24))
            }
        }.font(Font.custom("BIZUDGothic-Regular", fixedSize: 20))
        present(menu) { window in recordTree(r, "tree", window) }
        present(NavigationStack {
            Color.clear.toolbar {
                ToolbarItem(placement: .topBarTrailing) { menu }
            }
        }) { window in recordTree(r, "toolbar", window) }
        present(List { menu }) { window in recordTree(r, "row", window, skipsCells: false) }
    }
}
