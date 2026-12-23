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

// A class without a documentation page is written as "<private>".
@MainActor
private func name(_ r: Recorder, _ view: UIView) -> String {
    let name = String(describing: type(of: view))
    return r.publicClassNames.contains(name) ? name : "<private>"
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

// The class of each scroll view after the first, and of its superview.
@MainActor
func probe_SwiftUI_List_searchable_second_scroll_class(_ r: Recorder) {
    mounted(Screen(journal: Journal(), initial: 3)) { window, host in
        let field = descendants(window).compactMap { $0 as? UISearchTextField }.first
        field?.becomeFirstResponder()
        settle(window)
        let others = descendants(host.view).compactMap { $0 as? UIScrollView }.dropFirst()
        for (index, v) in others.enumerated() {
            let prefix = "presentedOther\(index)"
            r.record(prefix + "Class", name(r, v))
            r.record(prefix + "SuperviewClass", v.superview.map { name(r, $0) })
        }
        field?.resignFirstResponder()
        settle(window)
    }
}
