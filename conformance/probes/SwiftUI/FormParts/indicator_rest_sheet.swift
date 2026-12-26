// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var down: (@MainActor () -> Void)?
    var up: (@MainActor () -> Void)?
    var close: (@MainActor () -> Void)?
}

@MainActor
private func settle(_ window: UIWindow, _ seconds: TimeInterval) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: seconds)
    window.layoutIfNeeded()
}

// Shows the view in a window of its own, without animations, and restores the previous key window.
@MainActor
private func mounted<V: View>(_ journal: Journal, _ root: V, _ wait: TimeInterval, _ use: (UIWindow) -> Void) {
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US")))
    let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.endEditing(true)
        if let close = journal.close {
            close()
            settle(window, 0.1)
        }
        journal.down = nil
        journal.up = nil
        journal.close = nil
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle(window, wait)
    use(window)
}

private struct Content: View {
    let plain: Bool

    var body: some View {
        if plain {
            List { rows }.listStyle(.plain)
        } else {
            Form { rows }
        }
    }

    private var rows: some View {
        ForEach(0..<19) { index in
            Text("Row \(index)")
        }
    }
}

private struct Screen: View {
    let journal: Journal
    let plain: Bool
    @State private var shown = true

    var body: some View {
        let _ = (journal.close = { shown = false })
        Text("Behind the sheet")
            .sheet(isPresented: $shown) {
                Content(plain: plain)
                    .interactiveDismissDisabled()
            }
    }
}

@MainActor
private func scrollViews(_ view: UIView) -> [UIScrollView] {
    ((view as? UIScrollView).map { [$0] } ?? []) + view.subviews.flatMap { scrollViews($0) }
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func observe(_ r: Recorder, _ key: String, _ window: UIWindow) {
    let found = scrollViews(window)
    r.record(key + "ScrollCount", found.count)
    guard let scroll = found.first else { return }
    let marks = scroll.subviews.filter { abs($0.frame.width - 3) < 0.5 && $0.frame.height >= 3 }
    r.record(key + "Indicator", marks.map { numbers($0.convert($0.bounds, to: window)) }, as: .geometry)
    r.record(key + "Scroll", numbers(scroll.convert(scroll.bounds, to: window)), as: .geometry)
    r.record(key + "ContentSize", [Double(scroll.contentSize.width), Double(scroll.contentSize.height)],
             as: .geometry)
    let a = scroll.adjustedContentInset
    r.record(key + "Adjusted", [a.top, a.left, a.bottom, a.right].map(Double.init), as: .geometry)
    let s = scroll.safeAreaInsets
    r.record(key + "SafeArea", [s.top, s.left, s.bottom, s.right].map(Double.init), as: .geometry)
}

@MainActor
func probe_SwiftUI_FormParts_indicator_rest_sheet(_ r: Recorder) {
    for plain in [false, true] {
        let journal = Journal()
        mounted(journal, Screen(journal: journal, plain: plain), 0.3) { window in
            observe(r, plain ? "list" : "form", window)
        }
    }
}
