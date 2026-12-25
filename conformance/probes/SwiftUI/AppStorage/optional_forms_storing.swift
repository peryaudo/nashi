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

private struct Writer: View {
    let journal: Journal
    @AppStorage("o.flag") var flag: Bool?
    @AppStorage("o.ratio") var ratio: Double?
    @AppStorage("o.title") var title: String?
    @AppStorage("o.bytes") var bytes: Data?
    @AppStorage("o.stamp") var stamp: Date?
    @AppStorage("o.color") var color: Color3?
    @AppStorage("o.rank") var rank: Rank?
    @AppStorage("o.link") var link: URL?
    var body: some View {
        journal.body("writer", [show(flag), show(ratio), show(title), show(bytes), show(stamp), show(color), show(rank), show(link)].joined(separator: "|"))
        journal.actions["fill"] = {
            flag = true
            ratio = 6
            title = "filled"
            bytes = Data([0, 255])
            stamp = Date(timeIntervalSinceReferenceDate: 800_000.25)
            color = .blue
            rank = .top
            link = URL(string: "ftp://files.example.org/q%20r")!
        }
        journal.actions["clear"] = {
            flag = nil
            ratio = nil
            title = nil
            bytes = nil
            stamp = nil
            color = nil
            rank = nil
            link = nil
        }
        return Color.clear
    }
}

private func forms(_ store: UserDefaults) -> String {
    ["flag", "ratio", "title", "bytes", "stamp", "color", "rank", "link"].map { name in
        switch store.object(forKey: "o." + name) {
        case nil: return name + " absent"
        case is Data: return name + " data"
        case is Date: return name + " date"
        case let text as String: return name + " string " + text
        case let number as NSNumber: return name + " number \(plain(number))"
        default: return name + " other"
        }
    }.joined(separator: "|")
}

@MainActor
func probe_SwiftUI_AppStorage_optional_forms_storing(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.optional_forms_storing")
    defer { store.removePersistentDomain(forName: "nashi.appstorage.optional_forms_storing") }
    let journal = Journal()
    mount(Writer(journal: journal).defaultAppStorage(store), journal, r, steps: [
        ("filled", { journal.actions["fill"]?(); journal.note("filled", forms(store)) }),
        ("cleared", { journal.actions["clear"]?(); journal.note("cleared", forms(store)) })
    ])
}
