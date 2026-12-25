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
func probe_SwiftUI_AppStorage_dotted_key_through_another_given_object(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.dotted_key_through_another_given_object")
    defer { store.removePersistentDomain(forName: "nashi.appstorage.dotted_key_through_another_given_object") }
    let given = UserDefaults(suiteName: "nashi.appstorage.dotted_key_through_another_given_object")!
    // Puts the registrations of the process back as they were.
    let registrations = UserDefaults.standard.volatileDomain(forName: UserDefaults.registrationDomain)
    defer {
        UserDefaults.standard.removeVolatileDomain(forName: UserDefaults.registrationDomain)
        UserDefaults.standard.setVolatileDomain(registrations, forName: UserDefaults.registrationDomain)
    }
    store.set(1, forKey: "nashi.as.u29.given")
    let journal = Journal()
    mount(VStack {
        Reader(journal, "plain", AppStorage(wrappedValue: 0, "nashi.as.u29.given"), next: 50, text: { "\($0)" })
        Reader(journal, "maybe", AppStorage<Int?>("nashi.as.u29.given"), next: 60, text: { show($0) })
        Reader(journal, "holder", AppStorage(wrappedValue: 0, "held", store: given), next: 1, text: { "\($0)" })
    }
    .defaultAppStorage(store), journal, r, steps: [
        ("set", { given.set(2, forKey: "nashi.as.u29.given") }),
        ("tickedAfterSet", { for label in ["plain", "maybe"] { journal.actions["tick " + label]?() } }),
        ("removed", { given.removeObject(forKey: "nashi.as.u29.given") }),
        ("tickedAfterRemoved", { for label in ["plain", "maybe"] { journal.actions["tick " + label]?() } }),
        ("domainSet", { given.setPersistentDomain(["nashi.as.u29.given": 4], forName: "nashi.appstorage.dotted_key_through_another_given_object") }),
        ("tickedAfterDomainSet", { for label in ["plain", "maybe"] { journal.actions["tick " + label]?() } }),
        ("domainRemoved", { given.removePersistentDomain(forName: "nashi.appstorage.dotted_key_through_another_given_object") }),
        ("tickedAfterDomainRemoved", { for label in ["plain", "maybe"] { journal.actions["tick " + label]?() } }),
        ("registered", { given.register(defaults: ["nashi.as.u29.given": 6]) }),
        ("tickedAfterRegistered", { for label in ["plain", "maybe"] { journal.actions["tick " + label]?() } })
    ])
}
