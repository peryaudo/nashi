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

private struct Child: View {
    let journal: Journal
    @Bindable var model: Model
    var body: some View {
        let text = $model.name
        journal.body("child", model.name)
        journal.actions["write"] = { text.wrappedValue = "from-child" }
        return Color.clear
    }
}

private struct Parent: View {
    let journal: Journal
    @Bindable var model: Model
    var body: some View {
        journal.body("parent")
        return Child(journal: journal, model: $model.wrappedValue)
    }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_bindable_child_parameter(_ r: Recorder) {
    let journal = Journal()
    let object = Model("start")
    mount(Parent(journal: journal, model: object), journal, r, steps: [
        ("written", { journal.actions["write"]?(); journal.note("object", object.name) })
    ])
}
