// SPDX-License-Identifier: Apache-2.0
import Foundation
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


private struct Code: RawRepresentable, Equatable {
    var rawValue: String
    init(rawValue: String) { self.rawValue = rawValue }
    static func == (left: Code, right: Code) -> Bool { left.rawValue.first == right.rawValue.first }
}

private struct Coded: View {
    let journal: Journal
    @AppStorage("code") var code = Code(rawValue: "a0")
    var body: some View {
        journal.body("coded", code.rawValue)
        journal.actions["alike"] = { code = Code(rawValue: "a2") }
        journal.actions["unlike"] = { code = Code(rawValue: "b1") }
        return Color.clear
    }
}

private struct Flag: View {
    let journal: Journal
    @AppStorage("flag") var flag = false
    var body: some View {
        journal.body("flag", "\(flag)")
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_AppStorage_evaluations_custom_equality(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.evaluations_custom_equality")
    defer { store.removePersistentDomain(forName: "nashi.appstorage.evaluations_custom_equality") }
    store.set("a1", forKey: "code")
    store.set(true, forKey: "flag")
    let journal = Journal()
    mount(VStack {
        Coded(journal: journal)
        Flag(journal: journal)
    }
    .defaultAppStorage(store), journal, r, steps: [
        ("alike", { journal.actions["alike"]?() }),
        ("alikeDirect", { store.set("a3", forKey: "code") }),
        ("unlike", { journal.actions["unlike"]?() }),
        ("oneOverTrue", { store.set(1, forKey: "flag") }),
        ("trueOverOne", { store.set(true, forKey: "flag") })
    ])
}
