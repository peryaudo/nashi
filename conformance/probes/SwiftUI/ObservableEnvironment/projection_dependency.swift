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

private struct Field: View {
    let journal: Journal
    @Binding var text: String
    var body: some View {
        journal.body("field", text)
        return Text(text)
    }
}

private struct Maker: View {
    let journal: Journal
    @Environment(Model.self) private var model
    var body: some View {
        @Bindable var bound = model
        journal.body("maker")
        return Field(journal: journal, text: $bound.name)
    }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_projection_dependency(_ r: Recorder) {
    let journal = Journal()
    let object = Model("a")
    mount(Maker(journal: journal).environment(object), journal, r, steps: [
        ("changed", { object.name = "b" }),
        ("changedAgain", { object.name = "c" })
    ])
}
