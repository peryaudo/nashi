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

private struct Reader: View {
    let journal: Journal
    @AppStorage("nashi.as.both.count") var count = 1
    @AppStorage("nashi.as.both.bytes") var bytes = Data([1])
    @AppStorage("nashi.as.both.stamp") var stamp = Date(timeIntervalSinceReferenceDate: 1)
    @AppStorage("nashi.as.both.link") var link = URL(string: "https://example.org/own")!
    @AppStorage("nashi.as.both.color") var color = Color3.red
    @AppStorage("nashi.as.both.rank") var rank = Rank.low
    @AppStorage("nashi.as.both.count") var maybeCount: Int?
    @AppStorage("nashi.as.both.bytes") var maybeBytes: Data?
    @AppStorage("nashi.as.both.stamp") var maybeStamp: Date?
    @AppStorage("nashi.as.both.link") var maybeLink: URL?
    @AppStorage("nashi.as.both.color") var maybeColor: Color3?
    @AppStorage("nashi.as.both.rank") var maybeRank: Rank?
    var body: some View {
        journal.body("plain", [show(count), show(bytes), show(stamp), show(link), show(color), show(rank)].joined(separator: "|"))
        journal.body("optional", [show(maybeCount), show(maybeBytes), show(maybeStamp), show(maybeLink), show(maybeColor), show(maybeRank)].joined(separator: "|"))
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_AppStorage_stored_over_registered(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.stored_over_registered")
    let registration = store.volatileDomain(forName: UserDefaults.registrationDomain)
    defer {
        store.removeVolatileDomain(forName: UserDefaults.registrationDomain)
        store.register(defaults: registration)
        store.removePersistentDomain(forName: "nashi.appstorage.stored_over_registered")
    }
    store.register(defaults: [
        "nashi.as.both.count": 64,
        "nashi.as.both.bytes": Data([6, 4]),
        "nashi.as.both.stamp": Date(timeIntervalSinceReferenceDate: 640),
        "nashi.as.both.link": "/nashi/registered/below",
        "nashi.as.both.color": "green",
        "nashi.as.both.rank": 20
    ])
    store.set("not a number", forKey: "nashi.as.both.count")
    store.set("text", forKey: "nashi.as.both.bytes")
    store.set("text", forKey: "nashi.as.both.stamp")
    store.set(3, forKey: "nashi.as.both.link")
    store.set("violet", forKey: "nashi.as.both.color")
    store.set(25, forKey: "nashi.as.both.rank")
    let keys = ["count", "bytes", "stamp", "link", "color", "rank"].map { "nashi.as.both." + $0 }
    let journal = Journal()
    mount(Reader(journal: journal).defaultAppStorage(store), journal, r, steps: [
        ("uncovered", { for key in keys { store.removeObject(forKey: key) } })
    ])
}
