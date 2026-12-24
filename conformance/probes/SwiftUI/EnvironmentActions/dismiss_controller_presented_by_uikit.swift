// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
private final class Journal {
    var events: [String] = []
    var counts: [String: Int] = [:]
    var seen: [String: [String]] = [:]
    var changes: [String: [String]] = [:]
    var actions: [String: @MainActor () -> Void] = [:]
    var shown: @MainActor () -> Bool = { false }
}

@MainActor
private func withWindow(_ root: UIViewController, _ work: (UIWindow, () -> Void) -> Void) {
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    window.rootViewController = root
    window.makeKeyAndVisible()
    func settle() {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.10)
        window.layoutIfNeeded()
    }
    defer {
        if root.presentedViewController != nil {
            root.dismiss(animated: false)
            settle()
        }
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    settle()
    work(window, settle)
}

private struct Content: View {
    let journal: Journal
    let name: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        journal.counts[name, default: 0] += 1
        let action = dismiss
        journal.actions[name] = { action() }
        return Color.blue.frame(width: 80, height: 40)
            .onAppear { journal.events.append("appear:" + name) }
            .onDisappear { journal.events.append("disappear:" + name) }
    }
}

@MainActor
private func state(_ r: Recorder, _ label: String, _ journal: Journal, _ host: UIViewController) {
    r.record(label + "Shown", journal.shown())
    r.record(label + "Events", journal.events)
    r.record(label + "Counts", journal.counts)
    r.record(label + "Presented", host.presentedViewController != nil)
}

@MainActor
func probe_SwiftUI_EnvironmentActions_dismiss_controller_presented_by_uikit(_ r: Recorder) {
    let journal = Journal()
    let base = UIViewController()
    let host = UIHostingController(rootView: Content(journal: journal, name: "hosted"))
    withWindow(base) { _, settle in
        base.present(host, animated: false)
        settle()
        state(r, "presented", journal, base)
        journal.events = []
        journal.actions["hosted"]?()
        settle()
        settle()
        state(r, "after", journal, base)
        r.record("hasWindow", host.view.window != nil)
    }
}
