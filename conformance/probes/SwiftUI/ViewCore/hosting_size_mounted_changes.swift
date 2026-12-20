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

private struct Root: View {
    let journal: Journal
    let extraChildren: Int
    @State private var count = 2
    var body: some View {
        journal.note("body", count + extraChildren)
        journal.changes["count"] = { count = $0 }
        return ForEach(Array(0..<(count + extraChildren)), id: \.self) { index in
            Marker(name: String(index))
        }.onPreferenceChange(Frames.self) { journal.frames = $0 }
    }
}

@MainActor
func probe_SwiftUI_ViewCore_hosting_size_mounted_changes(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Root(journal: journal, extraChildren: 0))
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = host
    window.makeKeyAndVisible()
    for step in 0..<3 {
        if step == 1 { journal.changes["count"]?(4) }
        if step == 2 { host.rootView = Root(journal: journal, extraChildren: 3) }
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.045)
        let key = String(step)
        r.record("beforeSizing" + key, journal.counts)
        r.record("shownCount" + key, journal.values)
        r.record("frames" + key, journal.frames)
        let finite = host.sizeThatFits(in: CGSize(width: 100, height: 50))
        r.record("finite" + key, [Double(finite.width), Double(finite.height)])
        r.record("afterFinite" + key, journal.counts)
        let unbounded = host.sizeThatFits(in: CGSize(width: CGFloat.infinity, height: CGFloat.infinity))
        r.record("unbounded" + key, [Double(unbounded.width), Double(unbounded.height)])
        r.record("afterUnbounded" + key, journal.counts)
        r.snapshotCurrent("tree" + key, host.view)
        ProbeRunLoop.run(for: 0.025)
        r.record("late" + key, journal.counts)
    }
}
