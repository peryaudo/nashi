// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
private final class Journal {
    var seen: [String: [String]] = [:]
    var changes: [String: [String]] = [:]
}

private struct PhaseReader: View {
    let journal: Journal
    let name: String
    @Environment(\.scenePhase) private var phase

    var body: some View {
        journal.seen[name, default: []].append(String(describing: phase))
        return Color.blue.frame(width: 52, height: 18)
            .onChange(of: phase) { old, new in
                journal.changes[name, default: []].append(String(describing: old) + ">" + String(describing: new))
            }
    }
}

@MainActor
func probe_SwiftUI_EnvironmentActions_cedar_lantern_orchid(_ r: Recorder) {
    let journal = Journal()
    let root = VStack {
        PhaseReader(journal: journal, name: "upper")
        PhaseReader(journal: journal, name: "lower")
    }
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    func settle() {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.10)
        window.layoutIfNeeded()
    }
    func post(_ name: Notification.Name) {
        NotificationCenter.default.post(name: name, object: scene)
        settle()
    }
    defer {
        post(UIScene.willEnterForegroundNotification)
        post(UIScene.didActivateNotification)
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
    }
    window.rootViewController = UIHostingController(rootView: root)
    window.makeKeyAndVisible()
    settle()
    post(UIScene.didEnterBackgroundNotification)
    r.record("enteredSeen", journal.seen)
    r.record("enteredChanges", journal.changes)
    post(UIScene.willEnterForegroundNotification)
    r.record("returningSeen", journal.seen)
    r.record("returningChanges", journal.changes)
}
