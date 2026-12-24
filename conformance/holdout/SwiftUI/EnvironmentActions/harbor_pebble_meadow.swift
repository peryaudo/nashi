// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
private final class Journal {
    var events: [String] = []
    var actions: [String: @MainActor () -> Void] = [:]
    var shown: @MainActor () -> Bool = { false }
}

private struct Content: View {
    let journal: Journal
    let name: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let action = dismiss
        journal.actions[name] = { action() }
        return Color.green.frame(width: 70, height: 30)
    }
}

private struct Owner: View {
    let journal: Journal
    @State private var shown = false

    var body: some View {
        let binding = Binding(get: { shown }, set: { next in
            journal.events.append("write:" + String(next))
            shown = next
        })
        journal.actions["present"] = { shown = true }
        journal.shown = { shown }
        return Color.red.frame(width: 90, height: 50)
            .fullScreenCover(isPresented: binding, onDismiss: { journal.events.append("onDismiss") }) {
                VStack {
                    Content(journal: journal, name: "upper")
                    Content(journal: journal, name: "lower")
                }
            }
    }
}

@MainActor
func probe_SwiftUI_EnvironmentActions_harbor_pebble_meadow(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Owner(journal: journal))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    func settle() {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.12)
        window.layoutIfNeeded()
    }
    defer {
        if host.presentedViewController != nil {
            host.dismiss(animated: false)
            settle()
        }
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle()
    journal.actions["present"]?()
    settle()
    settle()
    journal.events = []
    journal.actions["lower"]?()
    r.record("immediateShown", journal.shown())
    settle()
    settle()
    r.record("shown", journal.shown())
    r.record("presented", host.presentedViewController != nil)
    r.record("events", journal.events)
}
