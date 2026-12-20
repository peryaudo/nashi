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
private struct NumberKey: EnvironmentKey {
    static let defaultValue = 13
}
private extension EnvironmentValues {
    var probeNumber: Int {
        get { self[NumberKey.self] }
        set { self[NumberKey.self] = newValue }
    }
}

private struct UnreadChild: View {
    let name: String
    let journal: Journal
    @Environment(\.probeNumber) private var number
    var body: some View {
        journal.note(name, 0)
        return Marker(name: name)
    }
}

private struct Intermediate: View {
    let journal: Journal
    var body: some View {
        journal.note("intermediate", 0)
        return UnreadChild(name: "nested", journal: journal)
    }
}

private struct Reader: View {
    let journal: Journal
    @Environment(\.probeNumber) private var number
    var body: some View {
        journal.note("reader", number)
        return Marker(name: "reader")
    }
}

private struct Root: View {
    let journal: Journal
    @State private var number = 15
    var body: some View {
        journal.note("root", number)
        journal.changes["root"] = { number = $0 }
        return Group {
            UnreadChild(name: "direct", journal: journal)
            Intermediate(journal: journal)
            Reader(journal: journal)
        }.environment(\.probeNumber, number)
    }
}

@MainActor
func probe_SwiftUI_ViewCore_environment_never_read(_ r: Recorder) {
    let journal = Journal()
    observe(Root(journal: journal), journal, r, steps: [
        { journal.changes["root"]?(16) },
        { journal.changes["root"]?(19) },
        { journal.changes["root"]?(23) },
        { journal.changes["root"]?(15) }
    ])
}
