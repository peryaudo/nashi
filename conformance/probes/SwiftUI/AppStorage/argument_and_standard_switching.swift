// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreFoundation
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

private func plain(_ number: NSNumber) -> Any {
    if CFGetTypeID(number) == CFBooleanGetTypeID() { return number.boolValue }
    let type = String(cString: number.objCType)
    if type == "d" || type == "f" { return number.doubleValue }
    return number.intValue
}

private func describe(_ value: Any?) -> Any {
    guard let value else { return "absent" }
    if let data = value as? Data { return ["data": data.map { Int($0) }] }
    if let date = value as? Date { return ["date": date.timeIntervalSinceReferenceDate] }
    if let string = value as? String { return ["string": string] }
    if let number = value as? NSNumber { return ["number": plain(number)] }
    return "other"
}

private func stored(_ store: UserDefaults, _ suite: String, _ keys: [String]) -> [String: Any] {
    var result: [String: Any] = [:]
    for key in keys {
        result[key] = [
            "object": describe(store.object(forKey: key)),
            "persistent": describe(store.persistentDomain(forName: suite)?[key]),
            "registered": describe(store.volatileDomain(forName: UserDefaults.registrationDomain)[key])
        ]
    }
    return result
}

private struct Reader: View {
    let journal: Journal
    let label: String
    @AppStorage var value: String
    init(_ journal: Journal, _ label: String, store: UserDefaults?) {
        self.journal = journal
        self.label = label
        _value = AppStorage(wrappedValue: "none", "nashi.as.switching", store: store)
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
    @State private var given = false
    var body: some View {
        journal.body("owner", "\(given)")
        journal.actions["toggle"] = { given.toggle() }
        return VStack {
            Reader(journal, "optionalArgument", store: given ? stores[1] : nil)
            Reader(journal, "standardArgument", store: .standard)
            Reader(journal, "standardModifier", store: nil).defaultAppStorage(.standard)
        }
        .defaultAppStorage(stores[0])
    }
}

@MainActor
func probe_SwiftUI_AppStorage_argument_and_standard_switching(_ r: Recorder) {
    let names = ["nashi.appstorage.argument_and_standard_switching.a", "nashi.appstorage.argument_and_standard_switching.b"]
    let stores = names.map(emptySuite)
    let key = "nashi.as.switching"
    UserDefaults.standard.removeObject(forKey: key)
    defer {
        for (store, name) in zip(stores, names) { store.removePersistentDomain(forName: name) }
        UserDefaults.standard.removeObject(forKey: key)
    }
    stores[0].set("environment", forKey: key)
    stores[1].set("argument", forKey: key)
    let journal = Journal()
    mount(Owner(journal: journal, stores: stores), journal, r, steps: [
        ("standardSet", { UserDefaults.standard.set("standard set", forKey: key) }),
        ("argumentGiven", { journal.actions["toggle"]?() }),
        ("argumentWritten", {
            journal.actions["optionalArgument"]?()
            journal.note("held", (stores + [UserDefaults.standard]).map { $0.string(forKey: key) ?? "nil" }.joined(separator: "|"))
        }),
        ("argumentWithdrawn", { journal.actions["toggle"]?() }),
        ("oldArgumentChanged", { stores[1].set("argument changed", forKey: key) }),
        ("standardRemoved", { UserDefaults.standard.removeObject(forKey: key) })
    ])
}
