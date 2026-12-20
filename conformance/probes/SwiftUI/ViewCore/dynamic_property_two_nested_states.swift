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
    var updateLog: [[Int]] = []
    var counts: [String: Int] = [:]
    var values: [String: Int] = [:]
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
        r.record(name + "UpdateLog", journal.updateLog)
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

private struct Nested: DynamicProperty {
    let note: (Int, Int, Int) -> Void
    @State var first = 2
    @State var second = 5
    var mutation = 10
    mutating func update() {
        mutation += 1
        note(first, second, mutation)
    }
}

private struct Root: View {
    let journal: Journal
    private var nested: Nested
    init(journal: Journal) {
        self.journal = journal
        nested = Nested(note: { first, second, mutation in
            journal.note("update", first)
            journal.values["updateSecond"] = second
            journal.values["updateMutation"] = mutation
            journal.updateLog.append([first, second, mutation])
        })
    }
    var body: some View {
        journal.note("body", nested.first)
        journal.values["bodySecond"] = nested.second
        journal.values["bodyMutation"] = nested.mutation
        journal.changes["first"] = { nested.first = $0 }
        journal.changes["second"] = { nested.second = $0 }
        return Marker(name: String(nested.first) + ":" + String(nested.second))
    }
}

@MainActor
func probe_SwiftUI_ViewCore_dynamic_property_two_nested_states(_ r: Recorder) {
    let journal = Journal()
    observe(Root(journal: journal), journal, r, steps: [
        { journal.changes["first"]?(17) },
        { journal.changes["second"]?(29) },
        { journal.changes["first"]?(4) },
        { journal.changes["second"]?(29) }
    ])
}
