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


private struct Parent: View {
    let journal: Journal
    let stores: [UserDefaults]
    @State private var tick = 0
    var body: some View {
        journal.body("parent", "\(tick)")
        journal.actions["bump"] = { tick += 1 }
        return VStack {
            Counter(journal, "same", "same", initial: 1)
            Counter(journal, "initial", "initial", initial: tick)
            Counter(journal, "key", "key\(tick)", initial: 1)
            Counter(journal, "store", "store", initial: 1, store: stores[tick % 2])
        }
    }
}

@MainActor
func probe_SwiftUI_AppStorage_evaluations_parent_update(_ r: Recorder) {
    let names = ["nashi.appstorage.evaluations_parent_update.a", "nashi.appstorage.evaluations_parent_update.b"]
    let stores = names.map(emptySuite)
    defer { for (store, name) in zip(stores, names) { store.removePersistentDomain(forName: name) } }
    let journal = Journal()
    mount(Parent(journal: journal, stores: stores).defaultAppStorage(stores[0]), journal, r, steps: [
        ("firstBump", { journal.actions["bump"]?() }),
        ("secondBump", { journal.actions["bump"]?() }),
        ("thirdBump", { journal.actions["bump"]?() })
    ])
}
