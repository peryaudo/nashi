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
    let key: String
    @AppStorage var count: Int
    @AppStorage var flag: Bool
    @AppStorage var ratio: Double
    @AppStorage var maybeCount: Int?
    @AppStorage var maybeFlag: Bool?
    @AppStorage var maybeRatio: Double?
    init(_ journal: Journal, _ key: String) {
        self.journal = journal
        self.key = key
        _count = AppStorage(wrappedValue: 77, key)
        _flag = AppStorage(wrappedValue: true, key)
        _ratio = AppStorage(wrappedValue: 7.5, key)
        _maybeCount = AppStorage(key)
        _maybeFlag = AppStorage(key)
        _maybeRatio = AppStorage(key)
    }
    var body: some View {
        journal.body(key, [show(count), show(flag), show(ratio), show(maybeCount), show(maybeFlag), show(maybeRatio)].joined(separator: "|"))
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_AppStorage_numbers_from_other_objects(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.numbers_from_other_objects")
    defer { store.removePersistentDomain(forName: "nashi.appstorage.numbers_from_other_objects") }
    store.set("41xy", forKey: "trailing")
    store.set("maybe", forKey: "word")
    store.set("", forKey: "empty")
    store.set("-6.75", forKey: "negative")
    store.set(Data([49]), forKey: "data")
    store.set(Date(timeIntervalSinceReferenceDate: 5), forKey: "date")
    store.set([1, 2], forKey: "array")
    store.set(["a": 1], forKey: "dictionary")
    store.set(-0.5, forKey: "fraction")
    let journal = Journal()
    let keys = ["trailing", "word", "empty", "negative", "data", "date", "array", "dictionary", "fraction"]
    mount(VStack {
        ForEach(keys, id: \.self) { Reader(journal, $0) }
    }
    .defaultAppStorage(store), journal, r)
}
