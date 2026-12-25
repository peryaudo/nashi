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

private struct Writer: View {
    let journal: Journal
    let label: String
    @AppStorage var value: Int
    init(_ journal: Journal, _ label: String, _ key: String) {
        self.journal = journal
        self.label = label
        _value = AppStorage(wrappedValue: 0, key)
    }
    var body: some View {
        journal.body(label, "\(value)")
        journal.actions[label] = { value = 5 }
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_AppStorage_equal_write_dotted_key(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.equal_write_dotted_key")
    defer { store.removePersistentDomain(forName: "nashi.appstorage.equal_write_dotted_key") }
    let journal = Journal()
    var steps: [(String, () -> Void)] = []
    for label in ["dotted", "plain"] {
        for phase in [" new", " equal", " equalAgain"] {
            steps.append((label + phase, { journal.actions[label]?() }))
        }
    }
    mount(VStack {
        Writer(journal, "dotted", "c.d")
        Writer(journal, "plain", "cd")
    }
    .defaultAppStorage(store), journal, r, steps: steps)
    r.record("held", [store.integer(forKey: "c.d"), store.integer(forKey: "cd")])
}
