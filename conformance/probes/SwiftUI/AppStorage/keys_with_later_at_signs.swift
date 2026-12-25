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
    @AppStorage var value: Int
    init(_ journal: Journal, _ label: String, _ key: String) {
        self.journal = journal
        self.label = label
        _value = AppStorage(wrappedValue: 0, key)
    }
    var body: some View {
        journal.body(label, "\(value)")
        journal.actions[label] = { value += 100 }
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_AppStorage_keys_with_later_at_signs(_ r: Recorder) {
    let names = ["nashi.appstorage.keys_with_later_at_signs.a", "nashi.appstorage.keys_with_later_at_signs.b"]
    let stores = names.map(emptySuite)
    defer { for (store, name) in zip(stores, names) { store.removePersistentDomain(forName: name) } }
    let store = stores[0]
    let unknown = UserDefaults(suiteName: names[0])!
    let keys = [("later", "u@v"), ("both", "@u.v"), ("dotted", "u.v"), ("trailing", "uv@")]
    let journal = Journal()
    var steps: [(String, () -> Void)] = keys.map { label, key in ("direct " + label, { store.set(1, forKey: key) }) }
    steps += keys.map { label, _ in ("property " + label, { journal.actions[label]?() }) }
    steps.append(("otherKeyOfUnknownObject", { unknown.set(5, forKey: "elsewhere") }))
    steps.append(("ownKeysOfUnknownObject", { for (_, key) in keys { unknown.set(6, forKey: key) } }))
    steps.append(("otherStore", { stores[1].set(7, forKey: "u.v") }))
    mount(VStack {
        ForEach(keys, id: \.0) { Reader(journal, $0.0, $0.1) }
    }
    .defaultAppStorage(store), journal, r, steps: steps)
}
