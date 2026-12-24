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
    var readsOther = false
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

private struct Passer: View {
    let journal: Journal
    var body: some View {
        journal.body("passer")
        return Reader(journal: journal)
    }
}

private struct Holder: View {
    let journal: Journal
    @Environment(Model.self) private var model: Model?
    var body: some View {
        journal.body("holder")
        return Passer(journal: journal)
    }
}

// Reads `name` until `readsOther` is set, then `other` and no longer `name`.
private struct Switcher: View {
    let journal: Journal
    @Environment(Model.self) private var model: Model?
    var body: some View {
        guard let model else { return Color.clear }
        journal.body("switcher", model.readsOther ? "other:" + String(model.other) : "name:" + model.name)
        return Color.clear
    }
}

// Reads `name` only while its own state says so.
private struct Flagged: View {
    let journal: Journal
    @Environment(Model.self) private var model: Model?
    @State private var flag = true
    var body: some View {
        journal.actions["clearFlag"] = { flag = false }
        journal.body("flagged", flag ? model?.name ?? "nil" : "")
        return Color.clear
    }
}

// Reads `name` while its own state says so, then `other` instead.
private struct Redirected: View {
    let journal: Journal
    @Environment(Model.self) private var model: Model?
    @State private var flag = true
    var body: some View {
        guard let model else { return Color.clear }
        journal.actions["redirect"] = { flag = false }
        journal.body("redirected", flag ? "name:" + model.name : "other:" + String(model.other))
        return Color.clear
    }
}

@Observable private final class Trio {
    var a = "a"
    var b = "b"
    var c = "c"
}

// Its own state moves it from `a` to `b` to `c`.
private struct Stepped: View {
    let journal: Journal
    @Environment(Trio.self) private var trio: Trio?
    @State private var step = 0
    var body: some View {
        guard let trio else { return Color.clear }
        journal.actions["advance"] = { step += 1 }
        journal.body("stepped", step == 0 ? trio.a : step == 1 ? trio.b : trio.c)
        return Color.clear
    }
}

private struct Owner: View {
    let journal: Journal
    let model: Model
    var body: some View {
        journal.body("owner")
        return VStack {
            Holder(journal: journal)
            Switcher(journal: journal)
            Flagged(journal: journal)
        }
        .environment(model)
    }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_counts_read_property(_ r: Recorder) {
    let journal = Journal()
    let object = Model("a")
    // Its own object, so that no write comes before its switch.
    let separate = Model("s")
    let trio = Trio()
    mount(VStack {
        Owner(journal: journal, model: object)
        Redirected(journal: journal).environment(separate)
        Stepped(journal: journal).environment(trio)
    }, journal, r, steps: [
        ("changed", { object.name = "b" }),
        ("changedAgain", { object.name = "c" }),
        ("switched", { object.readsOther = true }),
        ("droppedChanged", { object.name = "d" }),
        ("droppedChangedAgain", { object.name = "e" }),
        ("takenChanged", { object.other = 1 }),
        ("flagCleared", { journal.actions["clearFlag"]?() }),
        ("unflaggedChanged", { object.name = "f" }),
        ("unflaggedChangedAgain", { object.name = "g" }),
        ("redirected", { journal.actions["redirect"]?() }),
        ("redirectedDroppedChanged", { separate.name = "t" }),
        ("redirectedDroppedChangedAgain", { separate.name = "u" }),
        ("redirectedTakenChanged", { separate.other = 1 }),
        ("steppedSecond", { journal.actions["advance"]?() }),
        ("steppedThird", { journal.actions["advance"]?() }),
        ("middleReadChanged", { trio.b = "b2" }),
        ("firstReadChanged", { trio.a = "a2" }),
        ("latestReadChanged", { trio.c = "c2" })
    ])
}
