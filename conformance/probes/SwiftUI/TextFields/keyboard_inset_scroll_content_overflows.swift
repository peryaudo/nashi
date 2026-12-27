// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var frames: [String: [Double]] = [:]
}

private struct Reader: View {
    let journal: Journal
    let name: String

    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            let _ = journal.frames[name] = [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
            Color.clear
        }
    }
}

private struct Root: View {
    let journal: Journal
    @State private var text = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(0..<30, id: \.self) { _ in
                    Color.clear.frame(height: 40)
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            HStack(spacing: 8) {
                TextField("Message", text: $text)
                    .font(Font.custom("BIZUDGothic-Regular", fixedSize: 17))
                    .background { Reader(journal: journal, name: "field") }
                Button {
                } label: {
                    Image(systemName: "xmark")
                }
                .disabled(text.isEmpty)
                .background { Reader(journal: journal, name: "button") }
            }
            .padding(.horizontal, 12)
            .frame(height: 50)
            .background { Reader(journal: journal, name: "row") }
        }
    }
}

@MainActor
private func subtree(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { subtree($0) }
}

// A text field being edited holds a scroll view of its own, which is not of the content under test.
@MainActor
private func scrollViews(_ view: UIView) -> [UIScrollView] {
    if view is UITextField { return [] }
    let own: [UIScrollView] = (view as? UIScrollView).map { [$0] } ?? []
    return own + view.subviews.flatMap { scrollViews($0) }
}

@MainActor
private func settle(_ window: UIWindow, _ seconds: Double) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: seconds)
    window.layoutIfNeeded()
}

// Per scroll view: frame in the window, content size, content offset, content inset and adjusted content inset.
@MainActor
private func capture(_ r: Recorder, _ phase: String, _ journal: Journal, _ window: UIWindow) {
    let values: [[Double]] = scrollViews(window).map { scroll -> [Double] in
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
    r.record(phase + ".scrollCount", values.count)
    if !values.isEmpty { r.record(phase + ".scrolls", values, as: .geometry) }
    r.record(phase + ".frames", journal.frames, as: .geometry)
    r.record(phase + ".first", subtree(window).compactMap { ($0 as? UITextField)?.isFirstResponder })
}

@MainActor
func probe_SwiftUI_TextFields_keyboard_inset_scroll_content_overflows(_ r: Recorder) {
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
        for field in subtree(window).compactMap({ $0 as? UITextField }) { _ = field.resignFirstResponder() }
        ProbeRunLoop.run(for: 0.02)
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    settle(window, 0.08)
    capture(r, "rest", journal, window)

    guard let field = subtree(window).compactMap({ $0 as? UITextField }).first else {
        r.record("fieldFound", false)
        return
    }
    _ = field.becomeFirstResponder()
    settle(window, 0.3)
    capture(r, "focused", journal, window)
    field.insertText("ab")
    settle(window, 0.08)
    r.record("text", field.text)
    capture(r, "typed", journal, window)
    _ = field.resignFirstResponder()
    settle(window, 0.3)
    capture(r, "resigned", journal, window)
}
