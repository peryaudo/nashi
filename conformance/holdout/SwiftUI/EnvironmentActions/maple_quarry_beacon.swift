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
        return Color.red.frame(width: 44, height: 28)
            .onChange(of: phase) { old, new in
                journal.changes[name, default: []].append(String(describing: old) + ">" + String(describing: new))
            }
    }
}

@MainActor
func probe_SwiftUI_EnvironmentActions_maple_quarry_beacon(_ r: Recorder) {
    let journal = Journal()
    let root = HStack {
        VStack { PhaseReader(journal: journal, name: "deep") }.environment(\.scenePhase, .inactive)
        PhaseReader(journal: journal, name: "outside")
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
    defer {
        NotificationCenter.default.post(name: UIScene.didActivateNotification, object: scene)
        settle()
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
    }
    window.rootViewController = UIHostingController(rootView: root)
    window.makeKeyAndVisible()
    settle()
    r.record("mountedSeen", journal.seen)
    NotificationCenter.default.post(name: UIScene.willDeactivateNotification, object: scene)
    settle()
    r.record("deactivatedSeen", journal.seen)
    r.record("deactivatedChanges", journal.changes)
}
