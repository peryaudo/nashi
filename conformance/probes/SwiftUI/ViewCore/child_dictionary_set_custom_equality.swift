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

private struct Payload: Hashable {
    let included: Int
    let ignored: Int
    static func == (lhs: Payload, rhs: Payload) -> Bool {
        lhs.included == rhs.included
    }
    func hash(into hasher: inout Hasher) {
        hasher.combine(included)
    }
}

private struct DictionaryChild: View {
    let journal: Journal
    let payloads: [Int: Payload]
    var body: some View {
        let first = payloads[1]!
        journal.note("dictionary", first.included)
        journal.values["dictionaryIgnored"] = first.ignored
        let display = payloads.keys.sorted().map { key in
            let value = payloads[key]!
            return String(key) + ":" + String(value.included) + ":" + String(value.ignored)
        }.joined(separator: ",")
        return Marker(name: "dictionary:" + display)
    }
}

private struct SetChild: View {
    let journal: Journal
    let payloads: Set<Payload>
    var body: some View {
        let ordered = payloads.sorted { $0.included < $1.included }
        journal.note("set", ordered[0].included)
        journal.values["setIgnored"] = ordered[0].ignored
        let display = ordered.map { String($0.included) + ":" + String($0.ignored) }.joined(separator: ",")
        return Marker(name: "set:" + display)
    }
}

private struct Root: View {
    let journal: Journal
    @State private var unrelated = 0
    @State private var included = 3
    @State private var ignored = 5
    var body: some View {
        journal.note("root", unrelated)
        journal.values["parentIncluded"] = included
        journal.values["parentIgnored"] = ignored
        journal.changes["unrelated"] = { unrelated = $0 }
        journal.changes["included"] = { included = $0 }
        journal.changes["ignored"] = { ignored = $0 }
        let first = Payload(included: included, ignored: ignored)
        let second = Payload(included: 17, ignored: 19)
        return Group {
            DictionaryChild(journal: journal, payloads: [1: first, 2: second])
            SetChild(journal: journal, payloads: [first, second])
        }
    }
}

@MainActor
func probe_SwiftUI_ViewCore_child_dictionary_set_custom_equality(_ r: Recorder) {
    let journal = Journal()
    observe(Root(journal: journal), journal, r, steps: [
        { journal.changes["unrelated"]?(1) },
        { journal.changes["unrelated"]?(2) },
        { journal.changes["ignored"]?(11) },
        { journal.changes["ignored"]?(13) },
        { journal.changes["included"]?(7) }
    ])
}
