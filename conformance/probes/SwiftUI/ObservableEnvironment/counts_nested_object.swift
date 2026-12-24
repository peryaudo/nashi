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

@Observable private final class Inner {
    var value = "a"
}

@Observable private final class Outer {
    var inner = Inner()
}

private struct Deep: View {
    let journal: Journal
    @Environment(Outer.self) private var outer
    var body: some View {
        journal.body("deep", outer.inner.value)
        return Color.clear
    }
}

private struct Shallow: View {
    let journal: Journal
    @Environment(Outer.self) private var outer
    var body: some View {
        _ = outer.inner
        journal.body("shallow")
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_counts_nested_object(_ r: Recorder) {
    let journal = Journal()
    let outer = Outer()
    let old = outer.inner
    let replacement = Inner()
    replacement.value = "z"
    mount(VStack {
        Deep(journal: journal)
        Shallow(journal: journal)
    }
    .environment(outer), journal, r, steps: [
        ("innerValue", { old.value = "b" }),
        ("innerReplaced", { outer.inner = replacement }),
        ("oldValue", { old.value = "c" })
    ])
}
