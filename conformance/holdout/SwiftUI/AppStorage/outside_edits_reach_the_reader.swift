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

private struct Counter: View {
    let journal: Journal
    let label: String
    @AppStorage var value: Int
    init(_ journal: Journal, _ label: String, _ key: String = "count", initial: Int = 0, store: UserDefaults? = nil) {
        self.journal = journal
        self.label = label
        _value = AppStorage(wrappedValue: initial, key, store: store)
    }
    var body: some View {
        journal.body(label, "\(value)")
        journal.actions[label] = { value += 100 }
        return Color.clear
    }
}


@MainActor
func probe_SwiftUI_AppStorage_outside_edits_reach_the_reader(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.outside_edits_reach_the_reader")
    defer { store.removePersistentDomain(forName: "nashi.appstorage.outside_edits_reach_the_reader") }
    let journal = Journal()
    let other = UserDefaults(suiteName: "nashi.appstorage.outside_edits_reach_the_reader")!
    func step(_ name: String, _ action: @escaping () -> Void) -> (String, () -> Void) {
        (name, { action(); journal.note(name, "at once \(journal.reads["view"]?.count ?? 0)") })
    }
    mount(Counter(journal, "view", "total.sum", initial: -1, store: store), journal, r, steps: [
        step("replacedDomain", { store.setPersistentDomain(["total.sum": 6, "extra": 1], forName: "nashi.appstorage.outside_edits_reach_the_reader") }),
        step("asText", { other.set("8", forKey: "total.sum") }),
        step("sameAsNumber", { other.set(8, forKey: "total.sum") }),
        step("emptiedDomain", { store.setPersistentDomain([:], forName: "nashi.appstorage.outside_edits_reach_the_reader") }),
        step("set", { other.set(9, forKey: "total.sum") }),
        step("removed", { other.removeObject(forKey: "total.sum") })
    ])
}
