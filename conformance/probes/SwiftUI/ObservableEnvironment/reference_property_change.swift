// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

private final class Journal: @unchecked Sendable {
    var reads: [String: [String]] = [:]
    var notes: [String: [String]] = [:]
    var actions: [String: () -> Void] = [:]
    func body(_ view: String, _ value: String = "") { reads[view, default: []].append(value) }
    func note(_ key: String, _ value: String) { notes[key, default: []].append(value) }
}

@MainActor
private func mount<V: View>(_ root: V, _ journal: Journal, _ r: Recorder, steps: [(String, () -> Void)] = []) {
    let host = UIHostingController(rootView: root)
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        journal.actions.removeAll()
        window.isHidden = true
        window.rootViewController = nil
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

@Observable private final class Model {
    var name: String
    var other = 0
    init(_ name: String) { self.name = name }
}

private struct Plain: View {
    let journal: Journal
    let model: Model
    var body: some View {
        journal.body("plain", model.name)
        return Color.clear
    }
}

private struct Silent: View {
    let journal: Journal
    let model: Model
    var body: some View {
        journal.body("silent")
        return Color.clear
    }
}

private struct Owner: View {
    let journal: Journal
    let next: Model
    @State var model: Model
    var body: some View {
        journal.body("owner")
        journal.actions["swap"] = { model = next }
        return VStack {
            Plain(journal: journal, model: model)
            Silent(journal: journal, model: model)
        }
    }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_reference_property_change(_ r: Recorder) {
    let journal = Journal()
    let first = Model("first")
    let second = Model("second")
    mount(Owner(journal: journal, next: second, model: first), journal, r, steps: [
        ("swapped", { journal.actions["swap"]?() }),
        ("oldChanged", { first.name = "stale" }),
        ("newChanged", { second.name = "fresh" })
    ])
}
