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

private struct Folded: Equatable {
    var raw: String
    static func == (a: Folded, b: Folded) -> Bool { a.raw.lowercased() == b.raw.lowercased() }
}

private struct Loose {
    var raw: String
}

@Observable private final class Box {
    var folded = Folded(raw: "a")
    var loose = Loose(raw: "a")
}

private struct FoldedReader: View {
    let journal: Journal
    @Environment(Box.self) private var box
    var body: some View {
        journal.body("folded", box.folded.raw)
        return Color.clear
    }
}

private struct LooseReader: View {
    let journal: Journal
    @Environment(Box.self) private var box
    var body: some View {
        journal.body("loose", box.loose.raw)
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_counts_custom_equal_write(_ r: Recorder) {
    let journal = Journal()
    let box = Box()
    mount(VStack {
        FoldedReader(journal: journal)
        LooseReader(journal: journal)
    }
    .environment(box), journal, r, steps: [
        ("comparesEqual", { box.folded = Folded(raw: "A") }),
        ("notEquatableSame", { box.loose = Loose(raw: "a") }),
        ("comparesDifferent", { box.folded = Folded(raw: "b") })
    ])
}
