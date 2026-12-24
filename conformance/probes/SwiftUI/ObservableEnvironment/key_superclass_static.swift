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

@Observable private class Base {
    var name: String
    init(_ name: String) { self.name = name }
}

private final class Derived: Base {}

private struct ByBoth: View {
    let journal: Journal
    var label: String
    @Environment(Base.self) private var base: Base?
    @Environment(Derived.self) private var derived: Derived?
    var body: some View {
        journal.body(label, (base?.name ?? "nil") + "," + (derived?.name ?? "nil"))
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_key_superclass_static(_ r: Recorder) {
    let journal = Journal()
    let upcast: Base = Derived("sub-as-base")
    mount(VStack {
        ByBoth(journal: journal, label: "alone").environment(upcast)
        ByBoth(journal: journal, label: "overSubclass").environment(upcast).environment(Derived("under"))
    }, journal, r)
}
