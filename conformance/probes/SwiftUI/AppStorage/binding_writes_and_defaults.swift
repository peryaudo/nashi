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

private struct Editor<Value>: View {
    let journal: Journal
    let label: String
    @Binding var value: Value
    let text: (Value) -> String
    let values: [String: Value]
    var body: some View {
        journal.body("child " + label, text(value))
        for (name, next) in values {
            journal.actions[label + " " + name] = { value = next }
        }
        return Color.clear
    }
}

private struct Owner: View {
    let journal: Journal
    @AppStorage("b.stamp") var stamp = Date(timeIntervalSinceReferenceDate: 12)
    @AppStorage("b.rank") var rank = Rank.mid
    @AppStorage("b.link") var link = URL(string: "https://example.org/start")!
    @AppStorage("b.flag") var flag: Bool?
    var body: some View {
        journal.body("owner", [show(stamp), show(rank), show(link), show(flag)].joined(separator: "|"))
        return VStack {
            Editor(journal: journal, label: "stamp", value: $stamp, text: { show($0) },
                   values: ["same": Date(timeIntervalSinceReferenceDate: 12), "next": Date(timeIntervalSinceReferenceDate: -3)])
            Editor(journal: journal, label: "rank", value: $rank, text: { show($0) }, values: ["same": .mid, "next": .low])
            Editor(journal: journal, label: "link", value: $link, text: { show($0) },
                   values: ["same": URL(string: "https://example.org/start")!, "next": URL(string: "https://example.org/next")!])
            Editor(journal: journal, label: "flag", value: $flag, text: { show($0) }, values: ["same": nil, "next": false])
        }
    }
}

private func held(_ store: UserDefaults) -> String {
    ["b.stamp", "b.rank", "b.link", "b.flag"].map { key in
        switch store.object(forKey: key) {
        case nil: return "absent"
        case is Data: return "data"
        case is Date: return "date"
        case let number as NSNumber: return "number \(plain(number))"
        default: return "other"
        }
    }.joined(separator: "|")
}

@MainActor
func probe_SwiftUI_AppStorage_binding_writes_and_defaults(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.binding_writes_and_defaults")
    defer { store.removePersistentDomain(forName: "nashi.appstorage.binding_writes_and_defaults") }
    let journal = Journal()
    let labels = ["stamp", "rank", "link", "flag"]
    var steps: [(String, () -> Void)] = []
    for (phase, value) in [("defaultOverAbsent", "same"), ("new", "next"), ("repeated", "next")] {
        steps.append((phase, {
            for label in labels { journal.actions[label + " " + value]?() }
            journal.note(phase, held(store))
        }))
    }
    steps.append(("erased", { journal.actions["flag same"]?(); journal.note("erased", held(store)) }))
    mount(Owner(journal: journal).defaultAppStorage(store), journal, r, steps: steps)
}
