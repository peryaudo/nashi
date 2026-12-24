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

private struct Tile: View {
    let journal: Journal
    var label = "reader"
    @Environment(Card.self) private var model: Card?
    var body: some View {
        journal.body(label, model?.title ?? "nil")
        return Color.clear
    }
}

private struct Cabinet: View {
    let journal: Journal
    let card: Card
    @State private var label = "x"
    var body: some View {
        journal.body("cabinet", label)
        journal.actions["relabel"] = { label += "x" }
        return HStack {
            Text(label)
            Tile(journal: journal, label: "tile")
        }
        .environment(card)
    }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_unrelated_refresh_keeps_provider(_ r: Recorder) {
    let journal = Journal()
    let card = Card("opal")
    mount(Cabinet(journal: journal, card: card), journal, r, steps: [
        ("relabeled", { journal.actions["relabel"]?() }),
        ("relabeledAgain", { journal.actions["relabel"]?() }),
        ("retitled", { card.title = "onyx" })
    ])
}
