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

private struct Watch: View {
    let journal: Journal
    @Environment(Model.self) private var model
    var body: some View {
        journal.body("watch", model.name)
        return Color.clear
    }
}

private struct Editor: View {
    let journal: Journal
    @Environment(Model.self) private var model
    var body: some View {
        @Bindable var bound = model
        let text = $bound.name
        journal.body("editor")
        journal.actions["write"] = { text.wrappedValue = "written" }
        journal.actions["read"] = { journal.note("binding", text.wrappedValue) }
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_bindable_body_local_write(_ r: Recorder) {
    let journal = Journal()
    let object = Model("start")
    mount(VStack {
        Editor(journal: journal)
        Watch(journal: journal)
    }
    .environment(object), journal, r, steps: [
        ("written", { journal.actions["write"]?(); journal.note("object", object.name) }),
        ("outside", { object.name = "external"; journal.actions["read"]?() })
    ])
}
