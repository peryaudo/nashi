// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [Double]] = [:]
    static func reduce(value: inout [String: [Double]], nextValue: () -> [String: [Double]]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal {
    var counts: [String: Int] = [:]
    var values: [String: Int] = [:]
    var displays: [String: String] = [:]
    var frames: [String: [Double]] = [:]
    var changes: [String: (Int) -> Void] = [:]
    func note(_ key: String, _ value: Int) {
        counts[key, default: 0] += 1
        values[key] = value
    }
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [
                name: [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
            ])
        }
    }
}

private struct Leaf: View {
    let name: String
    let journal: Journal
    var input: Int = 0
    @State private var value = 0
    var body: some View {
        journal.note(name, value + input)
        journal.changes[name] = { value = $0 }
        return Marker(name: name)
    }
}

@MainActor
private func observe<V: View>(_ root: V, _ journal: Journal, _ r: Recorder,
                              steps: [() -> Void]) {
    let host = UIHostingController(rootView: root.onPreferenceChange(Frames.self) {
        journal.frames = $0
    })
    r.record("initCounts", journal.counts)
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    _ = host.view
    r.record("loadCounts", journal.counts)
    window.rootViewController = host
    window.makeKeyAndVisible()
    r.record("attachCounts", journal.counts)
    func capture(_ name: String) {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.045)
        r.record(name + "Counts", journal.counts)
        r.record(name + "Values", journal.values)
        r.record(name + "Displays", journal.displays)
        if journal.frames.isEmpty {
            r.record(name + "Frames", journal.frames)
        } else {
            r.record(name + "Frames", journal.frames, as: .geometry)
        }
        r.snapshotCurrent(name + "Tree", host.view)
        ProbeRunLoop.run(for: 0.025)
        r.record(name + "LateCounts", journal.counts)
    }
    capture("initial")
    for (index, step) in steps.enumerated() {
        step()
        r.record("immediate" + String(index), journal.counts)
        window.layoutIfNeeded()
        r.record("layout" + String(index), journal.counts)
        capture("step" + String(index))
    }
}

private enum Payload {
    case callback(() -> Int)
    case tagged(Int, () -> Int, String)
    indirect case nested(Payload)

    var display: String {
        switch self {
        case .callback(let action):
            return String(action())
        case .tagged(let number, let action, let label):
            return String(number) + ":" + String(action()) + ":" + label
        case .nested(let child):
            return "nested:" + child.display
        }
    }
}

private struct Child: View {
    let name: String
    let journal: Journal
    let payload: Payload
    var body: some View {
        let display = payload.display
        journal.note(name, 0)
        journal.displays[name] = display
        return Marker(name: name + ":" + display)
    }
}

private final class CallbackValue {
    let number: Int
    init(_ number: Int) { self.number = number }
}

private struct Root: View {
    let journal: Journal
    let first: () -> Int
    let second: () -> Int
    @State private var unrelated = 0
    @State private var number = 3
    @State private var alternate = false
    @State private var nested = true

    var body: some View {
        journal.note("root", unrelated)
        journal.changes["unrelated"] = { unrelated = $0 }
        journal.changes["number"] = { number = $0 }
        journal.changes["alternate"] = { alternate = $0 != 0 }
        journal.changes["nested"] = { nested = $0 != 0 }
        let callback = alternate ? second : first
        let tagged = Payload.tagged(number, callback, "label")
        return Group {
            Child(name: "direct", journal: journal, payload: .callback(callback))
            Child(name: "tagged", journal: journal, payload: tagged)
            Child(name: "indirect", journal: journal, payload: nested ? .nested(tagged) : tagged)
        }
    }
}

@MainActor
func probe_SwiftUI_ViewCore_child_enum_callback_payloads(_ r: Recorder) {
    let journal = Journal()
    let first = CallbackValue(17)
    let second = CallbackValue(29)
    observe(Root(journal: journal, first: { first.number }, second: { second.number }), journal, r, steps: [
        { journal.changes["unrelated"]?(1) },
        { journal.changes["unrelated"]?(2) },
        { journal.changes["number"]?(7) },
        { journal.changes["alternate"]?(1) },
        { journal.changes["unrelated"]?(3) },
        { journal.changes["nested"]?(0) },
        { journal.changes["nested"]?(1) }
    ])
}
