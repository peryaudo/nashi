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
func probe_SwiftUI_AppStorage_nan_date_rewritten_through_the_property(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.nan_date_rewritten_through_the_property")
    defer { store.removePersistentDomain(forName: "nashi.appstorage.nan_date_rewritten_through_the_property") }
    let nan = Date(timeIntervalSinceReferenceDate: .nan)
    store.set(Date(timeIntervalSinceReferenceDate: 100), forKey: "when")
    store.set(Date(timeIntervalSinceReferenceDate: 100), forKey: "perhaps")
    let journal = Journal()
    mount(VStack {
        Reader(journal, "plain", AppStorage(wrappedValue: Date(timeIntervalSinceReferenceDate: 0), "when"), next: nan, text: { "\($0.timeIntervalSinceReferenceDate)" })
        Reader(journal, "maybe", AppStorage<Date?>("perhaps"), next: nan, text: { show($0?.timeIntervalSinceReferenceDate) })
    }
    .defaultAppStorage(store), journal, r, steps: [
        ("notANumber", { journal.actions["write plain"]?(); journal.actions["write maybe"]?() }),
        ("notANumberAgain", { journal.actions["write plain"]?(); journal.actions["write maybe"]?() }),
        ("notANumberThird", { journal.actions["write plain"]?(); journal.actions["write maybe"]?() }),
        ("number", { store.set(Date(timeIntervalSinceReferenceDate: 50), forKey: "when"); store.set(Date(timeIntervalSinceReferenceDate: 50), forKey: "perhaps") })
    ])
}
