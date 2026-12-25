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
func probe_SwiftUI_AppStorage_punctuated_keys(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.punctuated_keys")
    defer { store.removePersistentDomain(forName: "nashi.appstorage.punctuated_keys") }
    let journal = Journal()
    let keys = [("plain", "ab"), ("dotted", "a.b"), ("atSign", "@a"), ("spaced", "a b")]
    var steps: [(String, () -> Void)] = keys.map { label, key in
        ("direct " + label, { store.set(1, forKey: key) })
    }
    steps += keys.map { label, _ in ("property " + label, { journal.actions[label]?() }) }
    steps += keys.map { label, key in ("again " + label, { store.set(7, forKey: key) }) }
    mount(VStack {
        Counter(journal, "plain", "ab")
        Counter(journal, "dotted", "a.b")
        Counter(journal, "atSign", "@a")
        Counter(journal, "spaced", "a b")
    }
    .defaultAppStorage(store), journal, r, steps: steps)
    r.record("held", keys.map { store.integer(forKey: $0.1) })
}
