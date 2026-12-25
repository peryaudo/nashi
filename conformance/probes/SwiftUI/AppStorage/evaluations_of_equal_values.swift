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

private func show(_ value: Data?) -> String { value.map { "data \(Array($0))" } ?? "nil" }
private func show(_ value: Date?) -> String { value.map { "date \($0.timeIntervalSinceReferenceDate)" } ?? "nil" }
private func show(_ value: URL?) -> String { value.map { "url \($0.absoluteString)" } ?? "nil" }
private func show<T>(_ value: T?) -> String { value.map { "\($0)" } ?? "nil" }


private struct Field<Value>: View {
    let journal: Journal
    let label: String
    @AppStorage var value: Value
    let next: Value
    let text: (Value) -> String
    init(journal: Journal, label: String, value: AppStorage<Value>, next: Value, text: @escaping (Value) -> String) {
        self.journal = journal
        self.label = label
        _value = value
        self.next = next
        self.text = text
    }
    var body: some View {
        journal.body(label, text(value))
        journal.actions[label] = { value = next }
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_AppStorage_evaluations_of_equal_values(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.evaluations_of_equal_values")
    defer { store.removePersistentDomain(forName: "nashi.appstorage.evaluations_of_equal_values") }
    let url = URL(string: "https://example.com/n")!
    let date = Date(timeIntervalSinceReferenceDate: 50)
    let data = Data([3])
    let journal = Journal()
    let labels = ["flag", "ratio", "name", "when", "blob", "link"]
    func all() { for label in labels { journal.actions[label]?() } }
    mount(VStack {
        Field(journal: journal, label: "flag", value: AppStorage(wrappedValue: false, "flag"), next: true, text: { show($0) })
        Field(journal: journal, label: "ratio", value: AppStorage(wrappedValue: 0.5, "ratio"), next: 1.5, text: { show($0) })
        Field(journal: journal, label: "name", value: AppStorage(wrappedValue: "", "name"), next: "next", text: { show($0) })
        Field(journal: journal, label: "when", value: AppStorage(wrappedValue: Date(timeIntervalSinceReferenceDate: 0), "when"), next: date, text: { show($0) })
        Field(journal: journal, label: "blob", value: AppStorage(wrappedValue: Data(), "blob"), next: data, text: { show($0) })
        Field(journal: journal, label: "link", value: AppStorage(wrappedValue: URL(string: "https://example.com/o")!, "link"), next: url, text: { show($0) })
    }
    .defaultAppStorage(store), journal, r, steps: [
        ("new", { all() }),
        ("equalProperty", { all() }),
        ("equalDirect", {
            store.set(true, forKey: "flag")
            store.set(1.5, forKey: "ratio")
            store.set("next", forKey: "name")
            store.set(date, forKey: "when")
            store.set(data, forKey: "blob")
            store.set(url, forKey: "link")
        })
    ])
}
