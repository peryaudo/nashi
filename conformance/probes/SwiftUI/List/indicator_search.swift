// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

private final class Journal: @unchecked Sendable {
    var change: (() -> Void)?
}

private struct Screen: View {
    let journal: Journal
    let initial: Int
    @State private var query = ""
    var body: some View {
        NavigationStack {
            List(0..<initial, id: \.self) { _ in Color.red.frame(height: 50) }
                .navigationTitle("Rows")
                .searchable(text: $query)
        }
    }
}

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.12)
    window.layoutIfNeeded()
}

@MainActor
private func observe(_ r: Recorder, _ key: String, _ host: UIViewController) {
    let scrolls = descendants(host.view).compactMap { $0 as? UIScrollView }
    r.record(key + "ScrollCount", scrolls.count)
    guard let v = scrolls.first else { return }
    let marks = v.subviews.map { $0.frame }.filter { abs($0.width - 3) < 0.5 && $0.height >= 3 }
    let frames = marks.map { [Double($0.minX), Double($0.minY), Double($0.width), Double($0.height)] }
    r.record(key + "Indicator", frames, as: frames.isEmpty ? .value : .geometry)
    let b = v.bounds
    let i = v.contentInset
    let a = v.adjustedContentInset
    let s = v.safeAreaInsets
    r.record(key + "Bounds", [b.minX, b.minY, b.width, b.height].map(Double.init), as: .geometry)
    r.record(key + "ContentSize", [v.contentSize.width, v.contentSize.height].map(Double.init), as: .geometry)
    r.record(key + "Inset", [i.top, i.left, i.bottom, i.right].map(Double.init), as: .geometry)
    r.record(key + "Adjusted", [a.top, a.left, a.bottom, a.right].map(Double.init), as: .geometry)
    r.record(key + "SafeArea", [s.top, s.left, s.bottom, s.right].map(Double.init), as: .geometry)
}

// Says what each scroll view after the first one is. A class without a documentation page is written as "<private>".
@MainActor
private func identify(_ r: Recorder, _ key: String, _ host: UIViewController, _ window: UIWindow) {
    func name(_ view: UIView) -> String {
        let name = String(describing: type(of: view))
        return r.publicClassNames.contains(name) ? name : "<private>"
    }
    let others = descendants(host.view).compactMap { $0 as? UIScrollView }.dropFirst()
    for (index, v) in others.enumerated() {
        let prefix = key + "Other\(index)"
        let f = v.convert(v.bounds, to: window)
        let b = v.bounds
        r.record(prefix + "Class", name(v))
        r.record(prefix + "SuperviewClass", v.superview.map { name($0) })
        r.record(prefix + "WindowFrame", [f.minX, f.minY, f.width, f.height].map(Double.init), as: .geometry)
        r.record(prefix + "Bounds", [b.minX, b.minY, b.width, b.height].map(Double.init), as: .geometry)
        r.record(prefix + "ContentSize", [v.contentSize.width, v.contentSize.height].map(Double.init), as: .geometry)
        r.record(prefix + "IsHidden", v.isHidden)
        r.record(prefix + "Alpha", Double(v.alpha), as: .geometry)
    }
}

// Shows the screen in a window of its own, without animations, and restores the previous key window.
@MainActor
private func mounted(_ screen: Screen, _ use: (UIWindow, UIViewController) -> Void) {
    let host = UIHostingController(rootView: screen)
    let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        screen.journal.change = nil
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle(window)
    use(window, host)
}

@MainActor
func probe_SwiftUI_List_indicator_search(_ r: Recorder) {
    mounted(Screen(journal: Journal(), initial: 3)) { window, host in
        observe(r, "before", host)
        let field = descendants(window).compactMap { $0 as? UISearchTextField }.first
        r.record("fieldFound", field != nil)
        r.record("became", field?.becomeFirstResponder())
        settle(window)
        r.record("editing", field?.isFirstResponder)
        observe(r, "presented", host)
        identify(r, "presented", host, window)
        field?.resignFirstResponder()
    }
}
