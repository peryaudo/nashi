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

/// An animation that only notes that it was asked, and ends at once.
private struct Asked: CustomAnimation {
    let id: String
    let flag = Flag()
    static func == (lhs: Asked, rhs: Asked) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    nonisolated func animate<V: VectorArithmetic>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? {
        flag.set()
        return nil
    }
}

private final class Flag: @unchecked Sendable {
    private let lock = ProbeLock()
    private var stored = false
    var value: Bool { lock.lock(); defer { lock.unlock() }; return stored }
    func set() { lock.lock(); defer { lock.unlock() }; stored = true }
}

private struct Faded: View {
    let journal: Journal
    @AppStorage("shade") var shade = 1.0
    @State private var held = 1.0
    var body: some View {
        journal.body("faded", "\(shade) \(held)")
        let binding = $shade
        journal.actions["property"] = { shade = 0.75 }
        journal.actions["binding"] = { binding.wrappedValue = 0.5 }
        journal.actions["state"] = { held = 0.5 }
        return Color.red.frame(width: 40, height: 40).opacity(shade * held)
    }
}

@MainActor
func probe_SwiftUI_AppStorage_writes_inside_an_animation(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.writes_inside_an_animation")
    defer { store.removePersistentDomain(forName: "nashi.appstorage.writes_inside_an_animation") }
    let journal = Journal()
    let tags = ["property", "binding", "direct", "state"].map { Asked(id: $0) }
    // The mounting helper turns UIKit animations off; this probe needs them.
    func animated(_ tag: Asked, _ write: () -> Void) {
        UIView.setAnimationsEnabled(true)
        withAnimation(Animation(tag)) { write() }
    }
    mount(Faded(journal: journal).defaultAppStorage(store), journal, r, steps: [
        ("property", { animated(tags[0]) { journal.actions["property"]?() } }),
        ("binding", { animated(tags[1]) { journal.actions["binding"]?() } }),
        ("direct", { animated(tags[2]) { store.set(0.25, forKey: "shade") } }),
        // A state write beside them, so that an unasked animation above is not the host's doing.
        ("state", { animated(tags[3]) { journal.actions["state"]?() } })
    ])
    r.record("asked", tags.map { $0.flag.value })
}
