// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var text = ""
    var actions = 0
    var enabled: Bool?
    var frame = CGRect.zero
}

private struct Label: View {
    let journal: Journal
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        journal.enabled = isEnabled
        return Image(systemName: "xmark")
    }
}

private struct Root: View {
    let journal: Journal
    @State private var text = ""

    var body: some View {
        Color.clear.safeAreaInset(edge: .bottom, spacing: 0) {
            HStack(spacing: 8) {
                TextField("Message", text: Binding(get: { text }, set: { next in
                    journal.text = next
                    text = next
                }))
                .font(Font.custom("BIZUDGothic-Regular", fixedSize: 17))
                Button {
                    journal.actions += 1
                } label: {
                    Label(journal: journal)
                }
                .accessibilityLabel("Send message")
                .disabled(text.isEmpty)
                .background {
                    GeometryReader { proxy in
                        let _ = journal.frame = proxy.frame(in: .global)
                        Color.clear
                    }
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 50)
        }
    }
}

@MainActor
private func subtree(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { subtree($0) }
}

@MainActor
private func settle(_ window: UIWindow, _ seconds: Double = 0.08) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: seconds)
    window.layoutIfNeeded()
}

// No public call delivers a touch: the hit test stands for where a tap would go.
@MainActor
private func capture(_ r: Recorder, _ phase: String, _ journal: Journal, _ window: UIWindow) {
    let frame = journal.frame
    r.record(phase + "ButtonFrame", [Double(frame.minX), Double(frame.minY), Double(frame.width), Double(frame.height)],
             as: .geometry)
    r.record(phase + "ButtonEnabled", journal.enabled)
    let fields = subtree(window).compactMap { $0 as? UITextField }
    r.record(phase + "FieldFirst", fields.map { $0.isFirstResponder })
    let hit = window.hitTest(CGPoint(x: frame.midX, y: frame.midY), with: nil)
    r.record(phase + "HitFound", hit != nil)
    r.record(phase + "HitIsField", fields.contains { field in hit?.isDescendant(of: field) ?? false })
}

@MainActor
func probe_SwiftUI_TextFields_keyboard_inset_field_enables_button(_ r: Recorder) {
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
    settle(window)
    capture(r, "rest", journal, window)

    guard let field = subtree(window).compactMap({ $0 as? UITextField }).first else {
        r.record("fieldFound", false)
        return
    }
    _ = field.becomeFirstResponder()
    settle(window, 0.3)
    capture(r, "focused", journal, window)
    field.insertText("ab")
    settle(window)
    r.record("text", journal.text)
    capture(r, "typed", journal, window)
    r.record("actions", journal.actions)
}
