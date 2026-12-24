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

private final class Token {}

@Observable private final class Box {
    var text = "a"
    var number = 1
    var token = Token()
}

private struct Show: View {
    let journal: Journal
    let kind: String
    @Environment(Box.self) private var box
    var body: some View {
        switch kind {
        case "text": journal.body(kind, box.text)
        case "number": journal.body(kind, String(box.number))
        default:
            _ = box.token
            journal.body(kind)
        }
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_counts_equal_write(_ r: Recorder) {
    let journal = Journal()
    let box = Box()
    mount(VStack {
        Show(journal: journal, kind: "text")
        Show(journal: journal, kind: "number")
        Show(journal: journal, kind: "token")
    }
    .environment(box), journal, r, steps: [
        ("sameText", { box.text = "a" }),
        ("sameNumber", { box.number = 1 }),
        ("sameToken", { box.token = box.token }),
        ("newToken", { box.token = Token() })
    ])
}
