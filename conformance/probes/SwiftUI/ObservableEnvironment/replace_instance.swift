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

private struct Reader: View {
    let journal: Journal
    var label = "reader"
    @Environment(Model.self) private var model: Model?
    var body: some View {
        journal.body(label, model?.name ?? "nil")
        return Color.clear
    }
}

private struct Silent: View {
    let journal: Journal
    @Environment(Model.self) private var model: Model?
    var body: some View {
        journal.body("silent")
        return Color.clear
    }
}

private struct Owner: View {
    let journal: Journal
    @State var model: Model
    var body: some View {
        journal.body("owner")
        journal.actions["swap"] = { model = Model("second") }
        return VStack {
            Reader(journal: journal)
            Silent(journal: journal)
        }
        .environment(model)
    }
}

// Puts its instances in, one after another, over one reader, with no write in between.
private struct Sequence3: View {
    let journal: Journal
    var label = "sequence"
    let models: [Model]
    @State private var index = 0
    var body: some View {
        journal.actions[label] = { index += 1 }
        return Reader(journal: journal, label: label).environment(models[index])
    }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_replace_instance(_ r: Recorder) {
    let journal = Journal()
    let first = Model("first")
    let models = [Model("a"), Model("b"), Model("c")]
    let pair = [Model("d"), Model("e")]
    let trio = [Model("f"), Model("g"), Model("h")]
    mount(VStack {
        Owner(journal: journal, model: first)
        Sequence3(journal: journal, models: models)
        Sequence3(journal: journal, label: "newFirst", models: pair)
        Sequence3(journal: journal, label: "middleFirst", models: trio)
    }, journal, r, steps: [
        ("swapped", { journal.actions["swap"]?() }),
        ("oldChanged", { first.name = "stale" }),
        ("sequenceSecond", { journal.actions["sequence"]?() }),
        ("sequenceThird", { journal.actions["sequence"]?() }),
        ("firstOfThreeChanged", { models[0].name = "a2" }),
        ("secondOfThreeChanged", { models[1].name = "b2" }),
        ("thirdOfThreeChanged", { models[2].name = "c2" }),
        ("pairSwapped", { journal.actions["newFirst"]?() }),
        ("newWrittenFirst", { pair[1].name = "e2" }),
        ("oldWrittenAfter", { pair[0].name = "d2" }),
        ("trioSecond", { journal.actions["middleFirst"]?() }),
        ("trioThird", { journal.actions["middleFirst"]?() }),
        ("middleWrittenFirst", { trio[1].name = "g2" }),
        ("firstWrittenAfter", { trio[0].name = "f2" })
    ])
}
