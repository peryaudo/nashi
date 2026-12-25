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

private enum Color3: String { case red, green, blue }
private enum Rank: Int { case low = 10, mid = 20, top = 30 }

private struct Reader<Value>: View {
    let journal: Journal
    let label: String
    @AppStorage var value: Value
    let text: (Value) -> String
    var body: some View {
        journal.body(label, text(value))
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_AppStorage_unrecognized_and_unordered_changes(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.unrecognized_and_unordered_changes")
    defer { store.removePersistentDomain(forName: "nashi.appstorage.unrecognized_and_unordered_changes") }
    store.set("cyan", forKey: "color")
    store.set(11, forKey: "rank")
    store.set(1.0, forKey: "ratio")
    let journal = Journal()
    mount(VStack {
        Reader(journal: journal, label: "color", value: AppStorage(wrappedValue: Color3.red, "color"), text: { show($0) })
        Reader(journal: journal, label: "rank", value: AppStorage(wrappedValue: Rank.mid, "rank"), text: { show($0) })
        Reader(journal: journal, label: "ratio", value: AppStorage(wrappedValue: 0.5, "ratio"), text: { show($0) })
    }
    .defaultAppStorage(store), journal, r, steps: [
        ("otherUnknown", { store.set("teal", forKey: "color"); store.set(12, forKey: "rank") }),
        ("otherKind", { store.set(4, forKey: "color"); store.set("x", forKey: "rank") }),
        ("absent", { store.removeObject(forKey: "color"); store.removeObject(forKey: "rank") }),
        ("knownDefault", { store.set("red", forKey: "color"); store.set(20, forKey: "rank") }),
        ("notANumber", { store.set(Double.nan, forKey: "ratio") }),
        ("notANumberAgain", { store.set(Double.nan, forKey: "ratio") }),
        ("infinity", { store.set(Double.infinity, forKey: "ratio") })
    ])
}
