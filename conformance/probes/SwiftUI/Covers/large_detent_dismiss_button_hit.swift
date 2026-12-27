// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var writes: [Bool] = []
    var actions = 0
    var frame = CGRect.zero
    var show: (() -> Void)?
    var act: (@MainActor () -> Void)?
}

private struct Content: View {
    let journal: Journal
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let action = dismiss
        let act: @MainActor () -> Void = {
            journal.actions += 1
            action()
        }
        journal.act = act
        return Color.clear
            .overlay(alignment: .topTrailing) {
                Button(action: act) {
                    Image(systemName: "xmark")
                }
                .accessibilityLabel("Close panel")
                .background {
                    GeometryReader { proxy in
                        let _ = journal.frame = proxy.frame(in: .global)
                        Color.clear
                    }
                }
            }
    }
}

private struct Root: View {
    let journal: Journal
    @State private var shown = false

    var body: some View {
        journal.show = { shown = true }
        return Color.clear.sheet(isPresented: Binding(get: { shown }, set: { next in
            journal.writes.append(next)
            shown = next
        })) {
            Content(journal: journal).presentationDetents([.large])
        }
    }
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
    window.layoutIfNeeded()
}

// No public call delivers a touch: the hit test stands for where a tap would go, and the button's
// action is called from code.
@MainActor
func probe_SwiftUI_Covers_large_detent_dismiss_button_hit(_ r: Recorder) {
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
        controller.dismiss(animated: false)
        ProbeRunLoop.run(for: 0.05)
        journal.show = nil
        journal.act = nil
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    settle(window)
    journal.show?()
    settle(window)
    settle(window)

    let frame = journal.frame
    r.record("buttonFrame", [Double(frame.minX), Double(frame.minY), Double(frame.width), Double(frame.height)],
             as: .geometry)
    if let sheet = controller.presentedViewController?.view {
        let hit = window.hitTest(CGPoint(x: frame.midX, y: frame.midY), with: nil)
        r.record("hitFound", hit != nil)
        r.record("hitInsideSheet", hit?.isDescendant(of: sheet) ?? false)
    }
    r.record("actionsBefore", journal.actions)
    r.record("presentedBefore", controller.presentedViewController != nil)

    journal.act?()
    settle(window)
    settle(window)
    r.record("actionsAfter", journal.actions)
    r.record("writes", journal.writes)
    r.record("presentedAfter", controller.presentedViewController != nil)
}
