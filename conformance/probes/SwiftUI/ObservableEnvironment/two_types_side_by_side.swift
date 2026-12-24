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

@Observable private final class Second {
    var title: String
    var other = 0
    init(_ title: String) { self.title = title }
}

private struct Both: View {
    let journal: Journal
    @Environment(Model.self) private var model: Model?
    @Environment(Second.self) private var second: Second?
    var body: some View {
        journal.body("both", (model?.name ?? "nil") + "," + (second?.title ?? "nil"))
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_two_types_side_by_side(_ r: Recorder) {
    let journal = Journal()
    mount(Both(journal: journal).environment(Model("m")).environment(Second("s")), journal, r)
}
