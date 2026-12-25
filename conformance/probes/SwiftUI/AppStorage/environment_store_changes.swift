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


private struct Owner: View {
    let journal: Journal
    let stores: [UserDefaults]
    @State private var index = 0
    var body: some View {
        journal.body("owner")
        journal.actions["switch"] = { index = 1 - index }
        return Reader(journal, "child").defaultAppStorage(stores[index])
    }
}

@MainActor
func probe_SwiftUI_AppStorage_environment_store_changes(_ r: Recorder) {
    let names = ["nashi.appstorage.environment_store_changes.a", "nashi.appstorage.environment_store_changes.b"]
    let stores = names.map(emptySuite)
    defer { for (store, name) in zip(stores, names) { store.removePersistentDomain(forName: name) } }
    stores[0].set("first", forKey: "name")
    stores[1].set("second", forKey: "name")
    let journal = Journal()

    mount(Owner(journal: journal, stores: stores), journal, r, steps: [
        ("second", { journal.actions["switch"]?() }),
        ("firstChanged", { stores[0].set("first changed", forKey: "name") }),
        ("secondChanged", { stores[1].set("second changed", forKey: "name") }),
        ("written", {
            journal.actions["child"]?()
            journal.note("held", stores.map { $0.string(forKey: "name") ?? "nil" }.joined(separator: "|"))
        }),
        ("back", { journal.actions["switch"]?() })
    ])
}
