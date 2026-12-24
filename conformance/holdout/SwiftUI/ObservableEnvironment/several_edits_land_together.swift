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

@Observable private final class Card {
    var title: String
    var revision = 0
    init(_ title: String) { self.title = title }
}

private struct Summary: View {
    let journal: Journal
    @Environment(Card.self) private var card
    var body: some View {
        journal.body("summary", card.title + "#" + String(card.revision))
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_several_edits_land_together(_ r: Recorder) {
    let journal = Journal()
    let card = Card("one")
    mount(Summary(journal: journal).environment(card), journal, r, steps: [
        ("burst", {
            for index in 1...6 { card.revision = index }
            card.title = "two"
        }),
        ("same", { card.title = "two"; card.revision = 6 })
    ])
}
