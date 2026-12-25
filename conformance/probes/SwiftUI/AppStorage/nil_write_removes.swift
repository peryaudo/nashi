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
    @AppStorage("nashi.as.nil.count") var count: Int?
    @AppStorage("nashi.as.nil.name") var name: String?
    @AppStorage("nashi.as.nil.mode") var mode: Mode?
    @AppStorage("nashi.as.nil.link") var link: URL?
    var body: some View {
        journal.body("probe", [show(count), show(name), show(mode), show(link)].joined(separator: "|"))
        journal.actions["erase"] = {
            count = nil
            name = nil
            mode = nil
            link = nil
        }
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_AppStorage_nil_write_removes(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.nil_write_removes")
    let registration = store.volatileDomain(forName: UserDefaults.registrationDomain)
    defer {
        store.removeVolatileDomain(forName: UserDefaults.registrationDomain)
        store.register(defaults: registration)
        store.removePersistentDomain(forName: "nashi.appstorage.nil_write_removes")
    }
    store.register(defaults: ["nashi.as.nil.name": "registered"])
    store.set(4, forKey: "nashi.as.nil.count")
    store.set("set", forKey: "nashi.as.nil.name")
    store.set("high", forKey: "nashi.as.nil.mode")
    store.set(URL(string: "https://example.com/z")!, forKey: "nashi.as.nil.link")
    let journal = Journal()
    mount(Probe(journal: journal).defaultAppStorage(store), journal, r, steps: [
        ("erased", { journal.actions["erase"]?() })
    ])
    r.record("stored", stored(store, "nashi.appstorage.nil_write_removes", ["nashi.as.nil.count", "nashi.as.nil.name", "nashi.as.nil.mode", "nashi.as.nil.link"]))
}
