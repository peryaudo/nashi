// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

private final class Journal: @unchecked Sendable {
    var reads: [String: [String]] = [:]
    var notes: [String: [String]] = [:]
    var actions: [String: () -> Void] = [:]
    var once = false
    func body(_ view: String, _ value: String = "") { reads[view, default: []].append(value) }
    func note(_ key: String, _ value: String) { notes[key, default: []].append(value) }
}

@MainActor
private func mount<V: View>(_ root: V, _ journal: Journal, _ r: Recorder, steps: [(String, () -> Void)] = []) {
    let host = UIHostingController(rootView: root)
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        journal.actions["close"]?()
        ProbeRunLoop.run(for: 0.02)
        journal.actions.removeAll()
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    func settle() {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        window.layoutIfNeeded()
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle()
    r.record("mounted", journal.reads)
    for (phase, step) in steps {
        step()
        settle()
        r.record(phase, journal.reads)
    }
    if !journal.notes.isEmpty { r.record("notes", journal.notes) }
}

private func emptySuite(_ name: String) -> UserDefaults {
    let store = UserDefaults(suiteName: name)!
    store.removePersistentDomain(forName: name)
    return store
}


private struct Probe: View {
    let journal: Journal
    @AppStorage("title") var title = "start"
    var body: some View {
        journal.body("probe", title)
        let binding = $title
        journal.actions["initial"] = { title = "start" }
        journal.actions["bound"] = { binding.wrappedValue = "bound" }
        journal.actions["twice"] = { title = "x"; title = "bound" }
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_AppStorage_repeat_assignment_body_tally(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.repeat_assignment_body_tally")
    defer { store.removePersistentDomain(forName: "nashi.appstorage.repeat_assignment_body_tally") }
    let journal = Journal()
    mount(Probe(journal: journal).defaultAppStorage(store), journal, r, steps: [
        ("initialOnAbsent", { journal.actions["initial"]?() }),
        ("removed", { store.removeObject(forKey: "title") }),
        ("bound", { journal.actions["bound"]?() }),
        ("boundEqual", { journal.actions["bound"]?() }),
        ("roundTrip", { journal.actions["twice"]?() }),
        ("directEqual", { store.set("bound", forKey: "title") })
    ])
}
