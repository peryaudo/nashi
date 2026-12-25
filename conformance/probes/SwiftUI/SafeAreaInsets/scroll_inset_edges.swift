// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var frames: [String: [Double]] = [:]
    var focus: (@MainActor () -> Void)?
}

// Records the global frame and then the safe area insets (top, leading, bottom, trailing).
private struct Reader: View {
    let journal: Journal
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            let insets = proxy.safeAreaInsets
            let _ = journal.frames[name] = [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height),
                Double(insets.top), Double(insets.leading), Double(insets.bottom), Double(insets.trailing)]
            Color.clear
        }
    }
}

private extension View {
    func measured(_ name: String, _ journal: Journal) -> some View {
        background { Reader(journal: journal, name: name) }
    }
}

private let red = Color(.sRGB, red: 1, green: 0, blue: 0)
private let green = Color(.sRGB, red: 0, green: 1, blue: 0)
private let blue = Color(.sRGB, red: 0, green: 0, blue: 1)

@MainActor
private func scrollViews(_ view: UIView) -> [UIScrollView] {
    let own: [UIScrollView] = (view as? UIScrollView).map { [$0] } ?? []
    return own + view.subviews.flatMap { scrollViews($0) }
}

// Frame in the window, content size, content offset, content inset and adjusted content inset of each scroll view.
@MainActor
private func readScrolls(_ r: Recorder, _ key: String, _ root: UIView, _ window: UIWindow) {
    let values: [[Double]] = scrollViews(root).map { scroll -> [Double] in
        let frame = scroll.convert(scroll.bounds, to: window)
        let inset = scroll.contentInset
        let adjusted = scroll.adjustedContentInset
        let bounds: [Double] = [Double(frame.minX), Double(frame.minY), Double(frame.width), Double(frame.height)]
        let content: [Double] = [Double(scroll.contentSize.width), Double(scroll.contentSize.height),
                                 Double(scroll.contentOffset.x), Double(scroll.contentOffset.y)]
        let own: [Double] = [Double(inset.top), Double(inset.left), Double(inset.bottom), Double(inset.right)]
        let all: [Double] = [Double(adjusted.top), Double(adjusted.left), Double(adjusted.bottom), Double(adjusted.right)]
        return bounds + content + own + all
    }
    r.record(key + ".scrollCount", values.count)
    if !values.isEmpty { r.record(key + ".scrolls", values, as: .geometry) }
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ key: String, _ make: (Journal) -> V) {
    let journal = Journal()
    let window = UIWindow(frame: UIScreen.main.bounds)
    let host = UIHostingController(rootView: make(journal).environment(\.locale, Locale(identifier: "en_US")))
    window.rootViewController = host
    window.makeKeyAndVisible()
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.08)
    window.layoutIfNeeded()
    r.record(key + ".frames", journal.frames, as: .geometry)
    readScrolls(r, key, host.view, window)
}

@MainActor
private func content(_ journal: Journal) -> some View {
    VStack(spacing: 0) {
        ForEach(0..<3, id: \.self) { index in
            red.frame(height: 40).measured("row" + String(index), journal)
        }
    }
}

@MainActor
func probe_SwiftUI_SafeAreaInsets_scroll_inset_edges(_ r: Recorder) {
    observe(r, "none") { journal in ScrollView { content(journal) }.measured("scroll", journal) }
    observe(r, "bottom") { journal in
        ScrollView { content(journal) }.measured("scroll", journal)
            .safeAreaInset(edge: .bottom, spacing: 0) { blue.frame(height: 50).measured("bar", journal) }
    }
    observe(r, "top") { journal in
        ScrollView { content(journal) }.measured("scroll", journal)
            .safeAreaInset(edge: .top, spacing: 0) { blue.frame(height: 50).measured("bar", journal) }
    }
    observe(r, "leading") { journal in
        ScrollView { content(journal) }.measured("scroll", journal)
            .safeAreaInset(edge: .leading, spacing: 0) { blue.frame(width: 60).measured("bar", journal) }
    }
}
