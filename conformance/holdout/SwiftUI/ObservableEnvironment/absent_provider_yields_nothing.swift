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

@Observable private final class Stamp {
    var ink: String
    var other = 0
    init(_ ink: String) { self.ink = ink }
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

@MainActor
func probe_SwiftUI_ObservableEnvironment_absent_provider_yields_nothing(_ r: Recorder) {
    let journal = Journal()
    mount(HStack {
        VStack { Tile(journal: journal, label: "left").environment(Card("present")) }
        VStack { Tile(journal: journal, label: "right") }.environment(Stamp("blue"))
    }, journal, r)
}
