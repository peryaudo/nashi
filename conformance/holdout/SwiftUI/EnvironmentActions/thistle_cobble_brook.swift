// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
private final class Journal {
    var events: [String] = []
    var actions: [String: @MainActor () -> Void] = [:]
}

private struct Content: View {
    let journal: Journal
    let name: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let action = dismiss
        journal.actions[name] = { action() }
        return Color.green.frame(width: 72, height: 32)
    }
}

private struct Nested: View {
    let journal: Journal
    @State private var shown = false

    var body: some View {
        journal.actions["deeper"] = { shown = true }
        return Content(journal: journal, name: "first")
            .sheet(isPresented: $shown, onDismiss: { journal.events.append("innerDismiss") }) {
                Content(journal: journal, name: "second")
            }
    }
}

private struct Owner: View {
    let journal: Journal
    @State private var shown = false

    var body: some View {
        journal.actions["present"] = { shown = true }
        return Color.red.frame(width: 90, height: 50)
            .sheet(isPresented: $shown, onDismiss: { journal.events.append("outerDismiss") }) {
                Nested(journal: journal)
            }
    }
}

@MainActor
func probe_SwiftUI_EnvironmentActions_thistle_cobble_brook(_ r: Recorder) {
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
        ProbeRunLoop.run(for: 0.10)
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
    journal.actions["deeper"]?()
    settle()
    journal.events = []
    journal.actions["second"]?()
    journal.actions["second"]?()
    settle()
    settle()
    r.record("events", journal.events)
    r.record("outerStill", host.presentedViewController != nil)
    r.record("innerStill", host.presentedViewController?.presentedViewController != nil)
}
