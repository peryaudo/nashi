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

private func show<T>(_ value: T?) -> String { value.map { "\($0)" } ?? "nil" }

private struct Reader<Value>: View {
    let journal: Journal
    let label: String
    let next: Value
    let text: (Value) -> String
    @AppStorage var value: Value
    @State private var tick = 0
    init(_ journal: Journal, _ label: String, _ property: AppStorage<Value>, next: Value, text: @escaping (Value) -> String) {
        self.journal = journal
        self.label = label
        self.next = next
        self.text = text
        _value = property
    }
    var body: some View {
        journal.body(label, "\(text(value)) \(tick)")
        journal.actions["tick " + label] = { tick += 1 }
        journal.actions["write " + label] = { value = next }
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_AppStorage_unheard_dotted_key_then_earlier_value(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.unheard_dotted_key_then_earlier_value")
    defer { store.removePersistentDomain(forName: "nashi.appstorage.unheard_dotted_key_then_earlier_value") }
    let unknown = UserDefaults(suiteName: "nashi.appstorage.unheard_dotted_key_then_earlier_value")!
    store.set(1, forKey: "nashi.as.u34.solo")
    store.set(1, forKey: "nashi.as.u34.maybe")
    let journal = Journal()
    mount(VStack {
        Reader(journal, "plain", AppStorage(wrappedValue: 0, "nashi.as.u34.solo"), next: 50, text: { "\($0)" })
        Reader(journal, "maybe", AppStorage<Int?>("nashi.as.u34.maybe"), next: 60, text: { show($0) })
    }
    .defaultAppStorage(store), journal, r, steps: [
        ("unheardSet", { unknown.set(2, forKey: "nashi.as.u34.solo"); unknown.set(2, forKey: "nashi.as.u34.maybe") }),
        ("ticked", { for label in ["plain", "maybe"] { journal.actions["tick " + label]?() } }),
        ("writtenBack", { store.set(1, forKey: "nashi.as.u34.solo"); store.set(1, forKey: "nashi.as.u34.maybe") }),
        ("tickedAfterWrittenBack", { for label in ["plain", "maybe"] { journal.actions["tick " + label]?() } }),
        ("unheardRemoval", { unknown.removeObject(forKey: "nashi.as.u34.solo"); unknown.removeObject(forKey: "nashi.as.u34.maybe") }),
        ("tickedAfterRemoval", { for label in ["plain", "maybe"] { journal.actions["tick " + label]?() } }),
        ("earlierValueAgain", { store.set(1, forKey: "nashi.as.u34.solo"); store.set(1, forKey: "nashi.as.u34.maybe") })
    ])
}
