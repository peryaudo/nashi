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
    static let defaultValue = 11
}
private extension EnvironmentValues {
    var probeNumber: Int {
        get { self[NumberKey.self] }
        set { self[NumberKey.self] = newValue }
    }
}
private struct Child: View {
    let journal: Journal
    @Environment(\.probeNumber) private var number
    var body: some View {
        journal.note("owner", 0)
        return GeometryReader { proxy in
            let shown = proxy.size.width > 200 ? number : -1
            let _ = journal.note("closure", shown)
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [
                String(shown): [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
            ])
        }
    }
}
private struct Root: View {
    let journal: Journal
    @State private var number = 17
    var body: some View {
        journal.note("parent", number)
        journal.changes["environment"] = { number = $0 }
        return Child(journal: journal).environment(\.probeNumber, number)
            .onPreferenceChange(Frames.self) { journal.frames = $0 }
    }
}

@MainActor
func probe_SwiftUI_ViewCore_geometry_deferred_environment_width(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Root(journal: journal))
    let parent = UIViewController()
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    parent.addChild(host)
    host.view.frame = CGRect(x: 20, y: 35, width: 120, height: 180)
    parent.view.addSubview(host.view)
    host.didMove(toParent: parent)
    window.rootViewController = parent
    window.makeKeyAndVisible()
    for step in 0..<5 {
        if step == 1 { journal.changes["environment"]?(23) }
        if step == 2 { host.view.frame.size.width = 250 }
        if step == 3 { journal.changes["environment"]?(29) }
        if step == 4 { host.view.frame.size.width = 120 }
        window.layoutIfNeeded()
        host.view.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.045)
        let key = String(step)
        r.record("counts" + key, journal.counts)
        r.record("values" + key, journal.values)
        r.record("frames" + key, journal.frames)
        r.snapshotCurrent("tree" + key, host.view)
        ProbeRunLoop.run(for: 0.025)
        r.record("lateCounts" + key, journal.counts)
    }
}
