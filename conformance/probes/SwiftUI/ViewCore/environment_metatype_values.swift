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

private class Base {
    class var code: Int { 0 }
}
private final class First: Base {
    override class var code: Int { 1 }
}
private final class Second: Base {
    override class var code: Int { 2 }
}

private struct ConcreteKey: EnvironmentKey {
    static var defaultValue: Base.Type { First.self }
}
private struct ErasedKey: EnvironmentKey {
    static var defaultValue: Any.Type { First.self }
}
private extension EnvironmentValues {
    var probeConcrete: Base.Type {
        get { self[ConcreteKey.self] }
        set { self[ConcreteKey.self] = newValue }
    }
    var probeErased: Any.Type {
        get { self[ErasedKey.self] }
        set { self[ErasedKey.self] = newValue }
    }
}

private struct Concrete: View {
    let journal: Journal
    @Environment(\.probeConcrete) private var type
    var body: some View {
        journal.note("concrete", type.code)
        return Marker(name: "concrete:" + String(type.code))
    }
}

private struct Erased: View {
    let journal: Journal
    @Environment(\.probeErased) private var type
    var body: some View {
        journal.note("erased", type == First.self ? 1 : 2)
        return Marker(name: "erased:" + String(type == First.self ? 1 : 2))
    }
}

private struct Root: View {
    let journal: Journal
    @State private var phase = 0
    var body: some View {
        journal.note("root", phase)
        journal.changes["assign"] = { phase = $0 }
        let type: Base.Type = phase == 3 || phase == 4 ? Second.self : First.self
        return Group {
            Concrete(journal: journal).environment(\.probeConcrete, type)
            Erased(journal: journal).environment(\.probeErased, type)
        }
    }
}

@MainActor
func probe_SwiftUI_ViewCore_environment_metatype_values(_ r: Recorder) {
    let journal = Journal()
    observe(Root(journal: journal), journal, r, steps: [1, 2, 3, 4, 5].map { phase in
        { journal.changes["assign"]?(phase) }
    })
}
