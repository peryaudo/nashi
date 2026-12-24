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

private struct Editor: View {
    let journal: Journal
    @Bindable var model: Model
    var body: some View {
        let number = $model.other
        journal.body("editor")
        journal.actions["write"] = { number.wrappedValue += 5 }
        return Color.clear
    }
}

private struct Watch: View {
    let journal: Journal
    let model: Model
    var body: some View {
        journal.body("watch", String(model.other))
        return Color.clear
    }
}

private struct Owner: View {
    let journal: Journal
    let model: Model
    var body: some View {
        journal.body("owner")
        return VStack {
            Editor(journal: journal, model: model)
            Watch(journal: journal, model: model)
        }
    }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_bindable_property_write(_ r: Recorder) {
    let journal = Journal()
    let object = Model("m")
    mount(Owner(journal: journal, model: object), journal, r, steps: [
        ("written", { journal.actions["write"]?(); journal.note("object", String(object.other)) }),
        ("writtenAgain", { journal.actions["write"]?(); journal.note("object", String(object.other)) })
    ])
}
