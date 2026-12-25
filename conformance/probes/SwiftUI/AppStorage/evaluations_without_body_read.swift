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


private struct Unread: View {
    let journal: Journal
    @AppStorage("count") var count = 0
    var body: some View {
        journal.body("unread")
        return Color.clear
    }
}

private struct ActionReader: View {
    let journal: Journal
    @AppStorage("count") var count = 0
    var body: some View {
        journal.body("action")
        journal.actions["read"] = { journal.note("read", "\(count)") }
        journal.actions["write"] = { count += 10 }
        return Color.clear
    }
}

private struct AppearReader: View {
    let journal: Journal
    @AppStorage("count") var count = 0
    var body: some View {
        journal.body("appear")
        return Color.clear.onAppear { journal.note("appear", "\(count)") }
    }
}

private struct Child: View {
    let journal: Journal
    @Binding var count: Int
    var body: some View {
        journal.body("child", "\(count)")
        return Color.clear
    }
}

private struct Passer: View {
    let journal: Journal
    @AppStorage("count") var count = 0
    var body: some View {
        journal.body("passer")
        return Child(journal: journal, count: $count)
    }
}

@MainActor
func probe_SwiftUI_AppStorage_evaluations_without_body_read(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.evaluations_without_body_read")
    defer { store.removePersistentDomain(forName: "nashi.appstorage.evaluations_without_body_read") }
    let journal = Journal()
    mount(VStack {
        Unread(journal: journal)
        ActionReader(journal: journal)
        AppearReader(journal: journal)
        Passer(journal: journal)
    }
    .defaultAppStorage(store), journal, r, steps: [
        ("direct", { store.set(1, forKey: "count") }),
        ("actionRead", { journal.actions["read"]?() }),
        ("actionWrite", { journal.actions["write"]?() }),
        ("directAfterRead", { store.set(2, forKey: "count") }),
        ("actionReadAgain", { journal.actions["read"]?() })
    ])
}
