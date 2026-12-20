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

private struct Pair {
    var member = 2
    var other = 4
}

private struct DirectReader: View {
    let journal: Journal
    let name: String
    @Binding var value: Pair
    let reads: Bool
    var body: some View {
        journal.note(name, reads ? value.member : -1)
        return Marker(name: name)
    }
}

private struct IntReader: View {
    let journal: Journal
    let name: String
    @Binding var value: Int
    let reads: Bool
    var body: some View {
        journal.note(name, reads ? value : -1)
        return Marker(name: name)
    }
}

private struct Root: View {
    let journal: Journal
    @State private var a = 0
    @State private var b = Pair()
    var body: some View {
        journal.note("parent", a)
        journal.changes["a"] = { a = $0 }
        journal.changes["b"] = { b.member = $0 }
        return Group {
            DirectReader(journal: journal, name: "directReader", value: $b, reads: true)
            DirectReader(journal: journal, name: "directStores", value: $b, reads: false)
            IntReader(journal: journal, name: "memberReader", value: $b.member, reads: true)
            IntReader(journal: journal, name: "memberStores", value: $b.member, reads: false)
            IntReader(journal: journal, name: "constantReader", value: .constant(7), reads: true)
            IntReader(journal: journal, name: "constantStores", value: .constant(7), reads: false)
        }
    }
}

@MainActor
func probe_SwiftUI_ViewCore_projected_binding_parent_unrelated(_ r: Recorder) {
    let journal = Journal()
    observe(Root(journal: journal), journal, r, steps: [
        { journal.changes["a"]?(5) },
        { journal.changes["b"]?(8) },
        { journal.changes["a"]?(9) }
    ])
}
