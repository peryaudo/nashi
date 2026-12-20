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
    var retainedReferences: [ReferencePayload] = []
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

private final class ReferencePayload: Equatable {
    let included: Int
    let ignored: Int
    init(included: Int, ignored: Int) {
        self.included = included
        self.ignored = ignored
    }

    static func == (lhs: ReferencePayload, rhs: ReferencePayload) -> Bool {
        lhs.included == rhs.included
    }
}

private struct StringPayload: Equatable {
    let included: String
    let ignored: Int

    static func == (lhs: StringPayload, rhs: StringPayload) -> Bool {
        lhs.included == rhs.included
    }
}

private struct ReferenceChild: View {
    let name: String
    let journal: Journal
    let payload: ReferencePayload
    var body: some View {
        journal.note(name, payload.included)
        journal.values[name + "Ignored"] = payload.ignored
        let display = String(payload.included) + ":" + String(payload.ignored)
        journal.displays[name] = display
        return Marker(name: name + ":" + display)
    }
}

private struct StringChild: View {
    let journal: Journal
    let payload: StringPayload
    var body: some View {
        journal.note("string", payload.ignored)
        let display = payload.included + ":" + String(payload.ignored)
        journal.displays["string"] = display
        return Marker(name: "string:" + display)
    }
}

private struct Root: View {
    let journal: Journal
    let stored = ReferencePayload(included: 3, ignored: 5)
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
        let rebuilt = ReferencePayload(included: included, ignored: ignored)
        journal.retainedReferences.append(rebuilt)
        return Group {
            ReferenceChild(name: "rebuilt", journal: journal,
                           payload: rebuilt)
            ReferenceChild(name: "stored", journal: journal, payload: stored)
            StringChild(journal: journal,
                        payload: StringPayload(included: "included-value-" + String(included), ignored: ignored))
        }
    }
}

@MainActor
func probe_SwiftUI_ViewCore_child_reference_custom_equality(_ r: Recorder) {
    let journal = Journal()
    observe(Root(journal: journal), journal, r, steps: [
        { journal.changes["unrelated"]?(1) },
        { journal.changes["unrelated"]?(2) },
        { journal.changes["unrelated"]?(3) },
        { journal.changes["ignored"]?(11) },
        { journal.changes["ignored"]?(13) },
        { journal.changes["included"]?(7) }
    ])
}
