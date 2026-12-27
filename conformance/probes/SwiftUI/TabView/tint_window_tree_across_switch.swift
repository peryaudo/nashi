// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var writes: [Int] = []
}

private struct Root: View {
    let journal: Journal
    @State private var selection = 1

    var body: some View {
        TabView(selection: Binding(get: { selection }, set: { next in
            journal.writes.append(next)
            selection = next
        })) {
            Tab("First", systemImage: "star", value: 1) { Color.clear }
            Tab("Second", systemImage: "gear", value: 2) { Color.clear }
        }
        .tint(Color(.sRGB, red: 0.55, green: 0.3, blue: 0.05, opacity: 1))
    }
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func components(_ color: UIColor?, _ view: UIView) -> [Double] {
    guard let color else { return [] }
    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
    guard color.resolvedColor(with: view.traitCollection).getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
        return []
    }
    return [Double(red), Double(green), Double(blue), Double(alpha)]
}

private func isTabBar(_ view: UIView) -> Bool {
    var mirror: Mirror? = Mirror(reflecting: view)
    while let current = mirror {
        if String(describing: current.subjectType) == "UITabBar" { return true }
        mirror = current.superclassMirror
    }
    return false
}

@MainActor
private func subtree(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { subtree($0) }
}

@MainActor
private func elements(_ view: UIView, _ depth: Int = 0) -> [UIView] {
    if view.isHidden || view.alpha < 0.01 || depth > 40 { return [] }
    if view.isAccessibilityElement { return [view] }
    if let listed = view.accessibilityElements, !listed.isEmpty {
        return listed.flatMap { element in (element as? UIView).map { elements($0, depth + 1) } ?? [] }
    }
    let count = view.accessibilityElementCount()
    if count != NSNotFound, count > 0 {
        return (0..<min(count, 50)).flatMap { index in
            (view.accessibilityElement(at: index) as? UIView).map { elements($0, depth + 1) } ?? []
        }
    }
    return view.subviews.flatMap { elements($0, depth + 1) }
}

@MainActor
private func capture(_ r: Recorder, _ phase: String, _ window: UIWindow) {
    let bars = subtree(window).filter(isTabBar)
    r.record(phase + "BarCount", bars.count)
    if let bar = bars.first {
        r.record(phase + "BarFrame", numbers(bar.convert(bar.bounds, to: window)), as: .geometry)
        r.record(phase + "BarHidden", bar.isHidden)
        r.record(phase + "BarAlpha", Double(bar.alpha))
        r.record(phase + "BarOpacity", Double(bar.layer.opacity))
        r.record(phase + "BarTint", components(bar.tintColor, bar), as: .color)
        r.record(phase + "BarBackgroundColor", components(bar.backgroundColor, bar))
        // The distinct frames, with alpha and hiding, of the views inside the bar that are as wide as it.
        var backgrounds: [String: [Double]] = [:]
        for view in subtree(bar).dropFirst() where abs(view.bounds.width - bar.bounds.width) < 0.5 {
            let rect = numbers(view.convert(view.bounds, to: window))
            let row = rect + [Double(view.alpha), view.isHidden ? 1 : 0]
            backgrounds[row.map { String(Int(($0 * 100).rounded())) }.joined(separator: ",")] = row
        }
        let rows = backgrounds.keys.sorted().compactMap { backgrounds[$0] }
        r.record(phase + "BarBackgrounds", rows, as: rows.isEmpty ? .value : .geometry)
    }
    let found = elements(window)
    r.record(phase + "ElementLabels", found.map { $0.accessibilityLabel ?? "" })
    r.record(phase + "ElementSelected", found.map { $0.accessibilityTraits.contains(.selected) })
    r.record(phase + "ElementButton", found.map { $0.accessibilityTraits.contains(.button) })
    let frames = found.map { numbers($0.accessibilityFrame) }
    r.record(phase + "ElementFrames", frames, as: frames.isEmpty ? .value : .geometry)
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
    window.layoutIfNeeded()
}

@MainActor
func probe_SwiftUI_TabView_tint_window_tree_across_switch(_ r: Recorder) {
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
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    settle(window)

    let insets = window.safeAreaInsets
    r.record("windowSize", [Double(window.bounds.width), Double(window.bounds.height)], as: .geometry)
    r.record("windowInsets", [Double(insets.top), Double(insets.left), Double(insets.bottom), Double(insets.right)],
             as: .geometry)
    capture(r, "before", window)
    let second = elements(window).filter { $0.accessibilityLabel == "Second" }
    r.record("secondMatches", second.count)
    r.record("secondActivated", second.first?.accessibilityActivate())
    settle(window)
    r.record("writes", journal.writes)
    capture(r, "after", window)
}
