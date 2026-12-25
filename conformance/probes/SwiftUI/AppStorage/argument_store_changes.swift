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

private struct Reader: View {
    let journal: Journal
    let label: String
    @AppStorage var value: String
    init(_ journal: Journal, _ label: String, _ key: String = "name", store: UserDefaults? = nil) {
        self.journal = journal
        self.label = label
        _value = AppStorage(wrappedValue: "none", key, store: store)
    }
    var body: some View {
        journal.body(label, value)
        journal.actions[label] = { value = "from " + label }
        return Color.clear
    }
}

// Keeps every store handed out, one list for each reader.
private final class Made: @unchecked Sendable {
    let suite: String
    var stores: [String: [UserDefaults]] = [:]
    init(_ suite: String) { self.suite = suite }
    func store(_ label: String) -> UserDefaults {
        let store = UserDefaults(suiteName: suite)!
        stores[label, default: []].append(store)
        return store
    }
}

private struct Owner: View {
    let journal: Journal
    let stores: [UserDefaults]
    let made: Made
    @State private var index = 0
    @State private var round = 0
    var body: some View {
        journal.body("owner", "\(round)")
        journal.actions["switch"] = { index = 1 - index }
        journal.actions["again"] = { round += 1 }
        return VStack {
            Reader(journal, "child", store: stores[index])
            Reader(journal, "renewed", store: made.store("renewed"))
            ForEach(0..<2, id: \.self) { row in
                Reader(journal, "row\(row)", store: made.store("row\(row)"))
            }
        }
    }
}

@MainActor
func probe_SwiftUI_AppStorage_argument_store_changes(_ r: Recorder) {
    let names = ["nashi.appstorage.argument_store_changes.a", "nashi.appstorage.argument_store_changes.b", "nashi.appstorage.argument_store_changes.fresh"]
    let stores = names.map(emptySuite)
    defer { for (store, name) in zip(stores, names) { store.removePersistentDomain(forName: name) } }
    stores[0].set("first", forKey: "name")
    stores[1].set("second", forKey: "name")
    stores[2].set("fresh", forKey: "name")
    let made = Made(names[2])
    let journal = Journal()

    mount(Owner(journal: journal, stores: stores, made: made), journal, r, steps: [
        ("second", { journal.actions["switch"]?() }),
        ("firstChanged", { stores[0].set("first changed", forKey: "name") }),
        ("secondChanged", { stores[1].set("second changed", forKey: "name") }),
        ("written", {
            journal.actions["child"]?()
            journal.note("held", stores.map { $0.string(forKey: "name") ?? "nil" }.joined(separator: "|"))
        }),
        ("back", { journal.actions["switch"]?() }),
        ("again", { journal.actions["again"]?() }),
        ("againOnceMore", { journal.actions["again"]?() }),
        ("renewedFirstObject", { made.stores["renewed"]?.first?.set("first object of renewed", forKey: "name") }),
        ("renewedNewestObject", { made.stores["renewed"]?.last?.set("newest object of renewed", forKey: "name") }),
        ("row0FirstObject", { made.stores["row0"]?.first?.set("first object of row0", forKey: "name") }),
        ("row0NewestObject", { made.stores["row0"]?.last?.set("newest object of row0", forKey: "name") }),
        ("renewedProperty", {
            journal.actions["renewed"]?()
            journal.note("freshHeld", UserDefaults(suiteName: made.suite)!.string(forKey: "name") ?? "nil")
        })
    ])
    r.record("distinctObjects", ["renewed", "row0", "row1"].map { made.stores[$0].map { $0.count > 1 && $0.first !== $0.last } ?? false })
}
