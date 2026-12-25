// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

private final class Journal: @unchecked Sendable {
    var reads: [String: [String]] = [:]
    var notes: [String: [String]] = [:]
    var actions: [String: () -> Void] = [:]
    var once = false
    func body(_ view: String, _ value: String = "") { reads[view, default: []].append(value) }
    func note(_ key: String, _ value: String) { notes[key, default: []].append(value) }
}

@MainActor
private func mount<V: View>(_ root: V, _ journal: Journal, _ r: Recorder, steps: [(String, () -> Void)] = []) {
    let host = UIHostingController(rootView: root)
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        journal.actions["close"]?()
        ProbeRunLoop.run(for: 0.02)
        journal.actions.removeAll()
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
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

private func emptySuite(_ name: String) -> UserDefaults {
    let store = UserDefaults(suiteName: name)!
    store.removePersistentDomain(forName: name)
    return store
}

private func show<T>(_ value: T?) -> String { value.map { "\($0)" } ?? "nil" }

/// Goes a quarter of the way until a tenth of a second has passed and then ends, so that the values seen do not depend on frame times.
private struct Quarter: CustomAnimation {
    nonisolated func animate<V: VectorArithmetic>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? {
        guard time < 0.1 else { return nil }
        var part = value
        part.scale(by: 0.25)
        return part
    }
}

// Notes each value its body is given, repeats left out.
private struct Gauge: View, Animatable {
    let journal: Journal
    let label: String
    nonisolated var amount: Double
    nonisolated var animatableData: Double {
        get { amount }
        set { amount = newValue }
    }
    var body: some View {
        let text = "\((amount * 100).rounded() / 100)"
        if journal.reads[label]?.last != text { journal.body(label, text) }
        return Color.red.frame(width: amount, height: 10)
    }
}

private struct Sized: View {
    let journal: Journal
    @AppStorage("width") var width = 40.0
    @AppStorage("shade") var shade: Double?
    @State private var held = 40.0
    var body: some View {
        journal.actions["property"] = { width = 80; shade = 80 }
        journal.actions["state"] = { held = 80 }
        return VStack {
            Gauge(journal: journal, label: "default", amount: width)
            Gauge(journal: journal, label: "optional", amount: shade ?? 40)
            Gauge(journal: journal, label: "state", amount: held)
            Color.red.frame(width: 10, height: 10).opacity(width / 100)
        }
    }
}

@MainActor
func probe_SwiftUI_AppStorage_animated_size_written_through_the_store(_ r: Recorder) {
    let store = emptySuite("nashi.appstorage.animated_size_written_through_the_store")
    defer { store.removePersistentDomain(forName: "nashi.appstorage.animated_size_written_through_the_store") }
    store.set(40.0, forKey: "width")
    store.set(40.0, forKey: "shade")
    let journal = Journal()
    // The mounting helper turns UIKit animations off; this probe needs them.
    func animated(_ write: () -> Void) {
        UIView.setAnimationsEnabled(true)
        withAnimation(Animation(Quarter())) { write() }
        ProbeRunLoop.run(for: 0.2)
    }
    mount(Sized(journal: journal).defaultAppStorage(store), journal, r, steps: [
        ("written", { animated { store.set(80.0, forKey: "width"); store.set(80.0, forKey: "shade") } }),
        // The same change of a state, to compare with.
        ("state", { animated { journal.actions["state"]?() } })
    ])
}
