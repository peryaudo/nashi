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

private enum Mode: String { case off, low, high }
private enum Level: Int { case one = 1, two, three }


private struct Probe: View {
    let journal: Journal
    @AppStorage("a") var intFromText = 50
    @AppStorage("b") var intFromNegative: Int?
    @AppStorage("c") var boolFromZero = true
    @AppStorage("d") var boolFromWord: Bool?
    @AppStorage("e") var doubleFromBool = -2.0
    @AppStorage("f") var textFromDouble: String?
    @AppStorage("g") var dataFromNumber = Data([7])
    @AppStorage("h") var dateFromText: Date?
    @AppStorage("i") var urlFromBool: URL?
    var body: some View {
        journal.body("probe", [show(intFromText), show(intFromNegative), show(boolFromZero), show(boolFromWord), show(doubleFromBool),
                               show(textFromDouble), show(dataFromNumber), show(dateFromText), show(urlFromBool)].joined(separator: "|"))
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_AppStorage_foreign_settings_through_typed_properties(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.foreign_settings_through_typed_properties")
    defer { store.removePersistentDomain(forName: "nashi.appstorage.foreign_settings_through_typed_properties") }
    store.set("12abc", forKey: "a")
    store.set(-3.9, forKey: "b")
    store.set(0, forKey: "c")
    store.set("no", forKey: "d")
    store.set(true, forKey: "e")
    store.set(4.25, forKey: "f")
    store.set(12, forKey: "g")
    store.set("2001-01-01", forKey: "h")
    store.set(false, forKey: "i")
    let journal = Journal()
    mount(Probe(journal: journal).defaultAppStorage(store), journal, r)
    r.record("stored", stored(store, "nashi.appstorage.foreign_settings_through_typed_properties", ["a", "b", "c", "d", "e", "f", "g", "h", "i"]))
}
