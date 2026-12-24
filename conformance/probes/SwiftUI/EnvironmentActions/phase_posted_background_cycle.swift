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

private struct PhaseReader: View {
    let journal: Journal
    let name: String
    @Environment(\.scenePhase) private var phase

    var body: some View {
        journal.counts[name, default: 0] += 1
        journal.seen[name, default: []].append(String(describing: phase))
        return Color.red.frame(width: 60, height: 24)
            .onChange(of: phase) { old, new in
                journal.changes[name, default: []].append(String(describing: old) + ">" + String(describing: new))
            }
    }
}

@MainActor
private func post(_ name: Notification.Name, _ window: UIWindow) {
    NotificationCenter.default.post(name: name, object: window.windowScene)
}

@MainActor
private func phaseState(_ r: Recorder, _ label: String, _ journal: Journal) {
    r.record(label + "Seen", journal.seen)
    r.record(label + "Changes", journal.changes)
    r.record(label + "Counts", journal.counts)
}

@MainActor
func probe_SwiftUI_EnvironmentActions_phase_posted_background_cycle(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: PhaseReader(journal: journal, name: "hosted"))
    withWindow(host) { window, settle in
        defer {
            post(UIScene.willEnterForegroundNotification, window)
            post(UIScene.didActivateNotification, window)
            settle()
        }
        let steps: [(String, Notification.Name)] = [
            ("willDeactivate", UIScene.willDeactivateNotification),
            ("didEnterBackground", UIScene.didEnterBackgroundNotification),
            ("willEnterForeground", UIScene.willEnterForegroundNotification),
            ("didActivate", UIScene.didActivateNotification),
        ]
        for (label, name) in steps {
            post(name, window)
            settle()
            phaseState(r, label, journal)
        }
    }
}
