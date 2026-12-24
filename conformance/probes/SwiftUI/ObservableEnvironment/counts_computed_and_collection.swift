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

@Observable private final class Basket {
    var items = ["a"]
    var unit = "x"
    var summary: String { unit + String(items.count) }
}

private struct Computed: View {
    let journal: Journal
    @Environment(Basket.self) private var basket
    var body: some View {
        journal.body("computed", basket.summary)
        return Color.clear
    }
}

private struct First: View {
    let journal: Journal
    @Environment(Basket.self) private var basket
    var body: some View {
        journal.body("first", basket.items.first ?? "none")
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_counts_computed_and_collection(_ r: Recorder) {
    let journal = Journal()
    let basket = Basket()
    mount(VStack {
        Computed(journal: journal)
        First(journal: journal)
    }
    .environment(basket), journal, r, steps: [
        ("appended", { basket.items.append("b") }),
        ("unitChanged", { basket.unit = "y" })
    ])
}
