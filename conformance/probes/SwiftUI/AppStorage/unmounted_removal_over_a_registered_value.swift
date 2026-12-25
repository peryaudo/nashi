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

@MainActor
func probe_SwiftUI_AppStorage_unmounted_removal_over_a_registered_value(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.unmounted_removal_over_a_registered_value")
    defer { store.removePersistentDomain(forName: "nashi.appstorage.unmounted_removal_over_a_registered_value") }
    // Puts the registrations of the process back as they were.
    let registrations = UserDefaults.standard.volatileDomain(forName: UserDefaults.registrationDomain)
    defer {
        UserDefaults.standard.removeVolatileDomain(forName: UserDefaults.registrationDomain)
        UserDefaults.standard.setVolatileDomain(registrations, forName: UserDefaults.registrationDomain)
    }
    store.register(defaults: ["own": 5, "beside": "registered"])
    let count = AppStorage(wrappedValue: 1, "own", store: store)
    let maybeCount = AppStorage<Int?>("own", store: store)
    let name = AppStorage(wrappedValue: "fallback", "beside", store: store)
    let maybeName = AppStorage<String?>("beside", store: store)
    func note(_ phase: String) {
        r.record(phase, [
            "heldForms": ["\(count.wrappedValue)", show(maybeCount.wrappedValue), name.wrappedValue, show(maybeName.wrappedValue)],
            "newForms": [
                "\(AppStorage(wrappedValue: 1, "own", store: store).wrappedValue)",
                show(AppStorage<Int?>("own", store: store).wrappedValue),
                AppStorage(wrappedValue: "fallback", "beside", store: store).wrappedValue,
                show(AppStorage<String?>("beside", store: store).wrappedValue)
            ],
            "objects": [show(store.object(forKey: "own")), show(store.object(forKey: "beside"))]
        ])
    }
    note("before")
    // "own" is written through the form that is read, "beside" through another property.
    count.wrappedValue = 8
    AppStorage(wrappedValue: "other", "beside", store: store).wrappedValue = "written"
    note("written")
    maybeCount.wrappedValue = nil
    AppStorage<String?>("beside", store: store).wrappedValue = nil
    note("cleared")
    maybeCount.wrappedValue = 9
    maybeName.wrappedValue = "again"
    note("writtenOptional")
    AppStorage<Int?>("own", store: store).wrappedValue = nil
    maybeName.wrappedValue = nil
    note("clearedByAnother")
}
