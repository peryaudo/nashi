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

private struct Reader: View {
    let journal: Journal
    let label: String
    @AppStorage var value: String
    init(_ journal: Journal, _ label: String, _ key: String = "name", store: UserDefaults? = nil) {
        self.journal = journal
        self.label = label
        _value = AppStorage(wrappedValue: "none", key, store: store)
    }
    var body: some View {
        journal.body(label, value)
        journal.actions[label] = { value = "from " + label }
        return Color.clear
    }
}


@MainActor
func probe_SwiftUI_AppStorage_store_selection(_ r: Recorder) {
    let names = ["nashi.appstorage.store_selection.a", "nashi.appstorage.store_selection.b", "nashi.appstorage.store_selection.c"]
    let key = "nashi.as.selection"
    let stores = names.map(emptySuite)
    defer {
        for (store, name) in zip(stores, names) { store.removePersistentDomain(forName: name) }
        UserDefaults.standard.removeObject(forKey: key)
    }
    for (store, text) in zip(stores, ["a", "b", "c"]) { store.set(text, forKey: key) }
    let journal = Journal()
    let tree = VStack {
        Reader(journal, "explicit", key, store: stores[2]).defaultAppStorage(stores[0])
        Reader(journal, "chain", key).defaultAppStorage(stores[1]).defaultAppStorage(stores[0])
        VStack {
            Reader(journal, "nearer", key).defaultAppStorage(stores[1])
            Reader(journal, "farther", key)
        }
        .defaultAppStorage(stores[0])
        Reader(journal, "outside", key)
    }
    func held() -> [String] {
        stores.map { $0.string(forKey: key) ?? "nil" } + [UserDefaults.standard.string(forKey: key) ?? "nil"]
    }
    mount(tree, journal, r, steps: ["explicit", "chain", "nearer", "farther", "outside"].map { label in
        (label, { journal.actions[label]?(); journal.note(label, held().joined(separator: "|")) })
    })
}
