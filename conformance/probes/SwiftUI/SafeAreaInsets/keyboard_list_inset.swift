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
    // A text field being edited holds a scroll view of its own, which is not of the content under test.
    if view is UITextField { return [] }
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

private struct Keyed<Content: View>: View {
    let journal: Journal
    let content: Content
    @FocusState private var focused: Bool
    @State private var text = ""
    var body: some View {
        journal.focus = { focused = true }
        return content.overlay(alignment: .top) { TextField("Name", text: $text).focused($focused) }
    }
}

@MainActor
private func textFields(_ view: UIView) -> [UITextField] {
    let own: [UITextField] = (view as? UITextField).map { [$0] } ?? []
    return own + view.subviews.flatMap { textFields($0) }
}

// Reads the frames at rest and again with the software keyboard up for a focused field.
@MainActor
private func observeKeyboard<V: View>(_ r: Recorder, _ key: String, _ make: (Journal) -> V) {
    let journal = Journal()
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    let keys = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
    let original = keys.count == 1 ? keys.first : nil
    let window = UIWindow(frame: UIScreen.main.bounds)
    let host = UIHostingController(rootView: Keyed(journal: journal, content: make(journal))
        .environment(\.locale, Locale(identifier: "en_US")))
    window.rootViewController = host
    window.makeKeyAndVisible()
    defer {
        for field in textFields(window) { _ = field.resignFirstResponder() }
        ProbeRunLoop.run(for: 0.02)
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    func settle(_ seconds: Double) {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: seconds)
        window.layoutIfNeeded()
    }
    func capture(_ phase: String) {
        r.record(phase + ".frames", journal.frames, as: .geometry)
        r.record(phase + ".first", textFields(window).map { $0.isFirstResponder })
        readScrolls(r, phase, host.view, window)
    }
    settle(0.08)
    capture(key + ".rest")
    journal.focus?()
    settle(0.3)
    capture(key + ".up")
}

@MainActor
func probe_SwiftUI_SafeAreaInsets_keyboard_list_inset(_ r: Recorder) {
    observeKeyboard(r, "list") { journal in
        List {
            red.frame(height: 40).measured("row", journal)
        }
        .listStyle(.plain)
        .measured("list", journal)
        .safeAreaInset(edge: .bottom, spacing: 0) { blue.frame(height: 50).measured("bar", journal) }
    }
}
