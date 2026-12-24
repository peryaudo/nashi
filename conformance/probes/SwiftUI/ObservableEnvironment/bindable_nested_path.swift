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

private struct Inner {
    var value = "a"
}

@Observable private final class Outer {
    var inner = Inner()
}

private struct Editor: View {
    let journal: Journal
    @Bindable var outer: Outer
    var body: some View {
        let value = $outer.inner.value
        journal.body("editor")
        journal.actions["write"] = { value.wrappedValue = "b" }
        return Color.clear
    }
}

private struct Watch: View {
    let journal: Journal
    let outer: Outer
    var body: some View {
        journal.body("watch", outer.inner.value)
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_bindable_nested_path(_ r: Recorder) {
    let journal = Journal()
    let outer = Outer()
    mount(VStack {
        Editor(journal: journal, outer: outer)
        Watch(journal: journal, outer: outer)
    }, journal, r, steps: [
        ("written", { journal.actions["write"]?(); journal.note("object", outer.inner.value) })
    ])
}
