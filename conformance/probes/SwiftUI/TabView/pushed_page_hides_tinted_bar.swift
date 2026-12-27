// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var push: (() -> Void)?
    var pop: (() -> Void)?
    var inset = CGRect.zero
}

private struct Root: View {
    let journal: Journal
    @State private var path: [Int] = []

    var body: some View {
        journal.push = { path = [1] }
        journal.pop = { path = [] }
        return TabView {
            Tab("First", systemImage: "star") {
                NavigationStack(path: $path) {
                    List {
                        Color.clear.frame(height: 40)
                        Color.clear.frame(height: 40)
                    }
                    .navigationDestination(for: Int.self) { _ in
                        ScrollView {
                            Color.clear.frame(height: 1200)
                        }
                        .safeAreaInset(edge: .bottom, spacing: 0) {
                            Color(.sRGB, red: 0, green: 0, blue: 1)
                                .frame(height: 50)
                                .background {
                                    GeometryReader { proxy in
                                        let _ = journal.inset = proxy.frame(in: .global)
                                        Color.clear
                                    }
                                }
                        }
                        .toolbar(.hidden, for: .tabBar)
                    }
                }
            }
            Tab("Second", systemImage: "gear") { Color.clear }
        }
        .tint(Color(.sRGB, red: 0.55, green: 0.3, blue: 0.05, opacity: 1))
    }
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

private func numbers(_ insets: UIEdgeInsets) -> [Double] {
    [Double(insets.top), Double(insets.left), Double(insets.bottom), Double(insets.right)]
}

// The public class a view is of or derives from, by reflected name, so that no private name is recorded.
private func kind(_ view: UIView) -> String {
    let named = ["UITabBar", "UINavigationBar", "UIVisualEffectView", "UIImageView", "UICollectionView", "UIScrollView"]
    var mirror: Mirror? = Mirror(reflecting: view)
    while let current = mirror {
        let name = String(describing: current.subjectType)
        if named.contains(name) { return name }
        mirror = current.superclassMirror
    }
    return "UIView"
}

private struct Seen {
    let view: UIView
    let shown: Bool
    let alpha: Double
}

// Every view under the window, with whether it and all above it are unhidden and the product of their alphas.
@MainActor
private func subtree(_ view: UIView, _ shown: Bool = true, _ alpha: Double = 1) -> [Seen] {
    let here = Seen(view: view, shown: shown && !view.isHidden, alpha: alpha * Double(view.alpha))
    return [here] + view.subviews.flatMap { subtree($0, here.shown, here.alpha) }
}

@MainActor
private func capture(_ r: Recorder, _ phase: String, _ journal: Journal, _ window: UIWindow) {
    let all = subtree(window)
    func frame(_ view: UIView) -> CGRect { view.convert(view.bounds, to: window) }

    let bars = all.filter { kind($0.view) == "UITabBar" }
    r.record(phase + "TabBarCount", bars.count)
    r.record(phase + "TabBarShown", bars.map { $0.shown && $0.alpha >= 0.01 })
    let barRows = bars.map { numbers(frame($0.view)) + [$0.alpha] }
    r.record(phase + "TabBarFrames", barRows, as: barRows.isEmpty ? .value : .geometry)

    let scrolls = all.filter { $0.shown && $0.alpha >= 0.01 }.compactMap { $0.view as? UIScrollView }
    r.record(phase + "ScrollKinds", scrolls.map { kind($0) })
    for (index, scroll) in scrolls.enumerated() {
        let name = phase + "Scroll" + String(index)
        r.record(name + "Frame", numbers(frame(scroll)), as: .geometry)
        r.record(name + "ContentInset", numbers(scroll.contentInset), as: .geometry)
        r.record(name + "AdjustedInset", numbers(scroll.adjustedContentInset), as: .geometry)
    }

    // The views as wide as the window that lie in its lowest 200 points: what stands behind a bottom inset.
    var rows: [String: (String, [Double])] = [:]
    for seen in all where seen.shown {
        let rect = frame(seen.view)
        guard rect.width >= window.bounds.width - 0.5, rect.minY >= window.bounds.height - 200,
              rect.height > 0 else { continue }
        let values = numbers(rect) + [seen.alpha]
        let name = kind(seen.view)
        let key = values.map { String(Int(($0 * 100).rounded()) + 1_000_000) }.joined(separator: ",") + name
        rows[key] = (name, values)
    }
    let sorted = rows.keys.sorted().compactMap { rows[$0] }
    r.record(phase + "BottomKinds", sorted.map { $0.0 })
    let frames = sorted.map { $0.1 }
    r.record(phase + "BottomFrames", frames, as: frames.isEmpty ? .value : .geometry)
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.12)
    window.layoutIfNeeded()
}

@MainActor
func probe_SwiftUI_TabView_pushed_page_hides_tinted_bar(_ r: Recorder) {
    let journal = Journal()
    let controller = UIHostingController(rootView: Root(journal: journal)
        .environment(\.locale, Locale(identifier: "en_US")))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = .light
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        journal.push = nil
        journal.pop = nil
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    settle(window)
    capture(r, "before", journal, window)
    journal.push?()
    settle(window)
    settle(window)
    let inset = journal.inset
    r.record("pushedInsetFrame", numbers(inset), as: .geometry)
    capture(r, "pushed", journal, window)
    journal.pop?()
    settle(window)
    settle(window)
    capture(r, "popped", journal, window)
}
