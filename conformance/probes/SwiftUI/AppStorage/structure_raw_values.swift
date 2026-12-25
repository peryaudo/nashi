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

// Equal when the last digits agree, so that equality differs from the raw value.
private struct Digit: RawRepresentable, Equatable {
    var rawValue: Int
    init(rawValue: Int) { self.rawValue = rawValue }
    static func == (left: Digit, right: Digit) -> Bool { left.rawValue % 10 == right.rawValue % 10 }
}

// Refuses odd numbers.
private struct Even: RawRepresentable {
    let rawValue: Int
    init?(rawValue: Int) {
        if rawValue % 2 != 0 { return nil }
        self.rawValue = rawValue
    }
}

// Refuses the empty string.
private struct Label3: RawRepresentable {
    let rawValue: String
    init?(rawValue: String) {
        if rawValue.isEmpty { return nil }
        self.rawValue = rawValue
    }
}

private struct Reader: View {
    let journal: Journal
    @AppStorage("s.digit") var digit = Digit(rawValue: 3)
    @AppStorage("s.even") var even = Even(rawValue: 8)!
    @AppStorage("s.label") var label = Label3(rawValue: "mine")!
    @AppStorage("s.digit") var maybeDigit: Digit?
    @AppStorage("s.even") var maybeEven: Even?
    @AppStorage("s.label") var maybeLabel: Label3?
    var body: some View {
        journal.body("reader", [show(digit.rawValue), show(even.rawValue), show(label.rawValue),
                                show(maybeDigit?.rawValue), show(maybeEven?.rawValue), show(maybeLabel?.rawValue)].joined(separator: "|"))
        journal.actions["alike"] = { digit = Digit(rawValue: 24) }
        journal.actions["fill"] = {
            maybeEven = Even(rawValue: 100)
            maybeLabel = Label3(rawValue: "theirs")
        }
        journal.actions["clear"] = { maybeDigit = nil; maybeEven = nil; maybeLabel = nil }
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_AppStorage_structure_raw_values(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.structure_raw_values")
    defer { store.removePersistentDomain(forName: "nashi.appstorage.structure_raw_values") }
    store.set(14, forKey: "s.digit")
    store.set(5, forKey: "s.even")
    store.set("", forKey: "s.label")
    let journal = Journal()
    let keys = ["s.digit", "s.even", "s.label"]
    func held(_ phase: String) { journal.note(phase, keys.map { show(store.object(forKey: $0)) }.joined(separator: "|")) }
    mount(Reader(journal: journal).defaultAppStorage(store), journal, r, steps: [
        ("alikeWritten", { journal.actions["alike"]?(); held("alikeWritten") }),
        ("alikeStored", { store.set(34, forKey: "s.digit") }),
        ("accepted", { store.set(6, forKey: "s.even"); store.set("given", forKey: "s.label") }),
        ("filled", { journal.actions["fill"]?(); held("filled") }),
        ("cleared", { journal.actions["clear"]?(); held("cleared") })
    ])
}
