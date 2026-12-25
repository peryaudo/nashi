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
func probe_SwiftUI_AppStorage_outside_changes(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.outside_changes")
    let other = UserDefaults(suiteName: "nashi.appstorage.outside_changes")!
    let registration = store.volatileDomain(forName: UserDefaults.registrationDomain)
    let key = "nashi.as.outside"
    defer {
        store.removeVolatileDomain(forName: UserDefaults.registrationDomain)
        store.register(defaults: registration)
        store.removePersistentDomain(forName: "nashi.appstorage.outside_changes")
    }
    // Given to the initializer of a property that never mounts, and to nothing else.
    let unmounted = UserDefaults(suiteName: "nashi.appstorage.outside_changes")!
    var kept: [AppStorage<Int>] = []
    let journal = Journal()
    func step(_ name: String, _ action: @escaping () -> Void) -> (String, () -> Void) {
        (name, { action(); journal.note(name, "at once \(journal.reads["view"]?.count ?? 0)") })
    }
    mount(Counter(journal, "view", key).defaultAppStorage(store), journal, r, steps: [
        step("sameObject", { store.set(1, forKey: key) }),
        step("otherObject", { other.set(2, forKey: key) }),
        step("removed", { store.removeObject(forKey: key) }),
        step("registered", { store.register(defaults: [key: 40]) }),
        step("domainSet", { store.setPersistentDomain([key: 50], forName: "nashi.appstorage.outside_changes") }),
        step("domainRemoved", { store.removePersistentDomain(forName: "nashi.appstorage.outside_changes") }),
        step("registeredByOtherObject", { other.register(defaults: [key: 60]) }),
        step("registeredByStandard", { UserDefaults.standard.register(defaults: [key: 70]) }),
        step("beforeUnmountedProperty", { unmounted.set(80, forKey: key) }),
        step("unmountedProperty", { kept.append(AppStorage(wrappedValue: 0, key, store: unmounted)) }),
        step("afterUnmountedProperty", { unmounted.set(81, forKey: key) })
    ])
}
