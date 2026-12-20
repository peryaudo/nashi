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

private final class Journal: @unchecked Sendable {
    private let lock = ProbeLock()
    private var entries: [String] = []
    var counts: [String: Int] = [:]
    var frames: [String: [Double]] = [:]
    var writes: [String: (Int) -> Void] = [:]
    var task: Task<Void, Never>?
    var done = false
    func event(_ text: String) {
        lock.lock()
        entries.append(text)
        lock.unlock()
    }
    func body(_ name: String, _ value: Int) {
        counts[name, default: 0] += 1
        event(name + ":" + String(value))
    }
    func readLog() -> [String] {
        lock.lock()
        defer { lock.unlock() }
        return entries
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
    let journal: Journal
    let value: Int
    var body: some View {
        journal.body("leaf", value)
        return Marker(name: "leaf:" + String(value))
    }
}

private final class Host<Content: View>: UIHostingController<Content> {
    var journal: Journal?
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        journal?.event("controller appeared")
    }
}

@MainActor
private func observe<V: View>(_ root: V, _ journal: Journal, _ r: Recorder,
                              steps: [() -> Void] = [], explicitLayout: Bool = true) {
    let host = Host(rootView: root.onPreferenceChange(Frames.self) { frames in
        journal.frames = frames
        journal.event("preference:" + frames.keys.sorted().joined(separator: ","))
    })
    host.journal = journal
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        journal.task?.cancel()
        journal.task = nil
        journal.writes.removeAll()
        window.isHidden = true
        window.rootViewController = nil
    }
    func capture(_ phase: String) {
        r.record(phase + "Counts", journal.counts)
        r.record(phase + "Log", journal.readLog())
        if journal.frames.isEmpty {
            r.record(phase + "Frames", journal.frames)
        } else {
            r.record(phase + "Frames", journal.frames, as: .geometry)
        }
        r.record(phase + "Done", journal.done)
    }
    capture("constructed")
    _ = host.view
    capture("loaded")
    window.rootViewController = host
    window.makeKeyAndVisible()
    capture("attached")
    window.layoutIfNeeded()
    capture("firstLayout")
    ProbeRunLoop.run(for: 0.05)
    capture("initial")
    r.snapshotCurrent("initialTree", host.view)
    for (index, step) in steps.enumerated() {
        let prefix = "step" + String(index)
        step()
        capture(prefix + "Written")
        if explicitLayout {
            window.layoutIfNeeded()
            capture(prefix + "Layout")
        }
        ProbeRunLoop.run(for: 0.06)
        capture(prefix + "Settled")
        r.snapshotCurrent(prefix + "Tree", host.view)
    }
}

private struct NumberKey: EnvironmentKey { static let defaultValue = 3 }
private struct OtherKey: EnvironmentKey { static let defaultValue = 5 }
private extension EnvironmentValues {
    var probeNumber: Int {
        get { self[NumberKey.self] }
        set { self[NumberKey.self] = newValue }
    }
    var probeOther: Int {
        get { self[OtherKey.self] }
        set { self[OtherKey.self] = newValue }
    }
}
private struct Stateful: ViewModifier {
    let journal: Journal
    @State private var stored = 0
    @Environment(\.probeNumber) private var number
    func body(content: Content) -> some View {
        journal.body("modifier", stored)
        journal.event("environment:" + String(number))
        journal.writes["stored:" + String(number)] = { stored = $0 }
        return Group {
            content.environment(\.probeOther, stored)
            Marker(name: "modifier:" + String(number) + ":" + String(stored))
                .onAppear { journal.event("appear:" + String(number)); stored = number }
        }
    }
}
private struct Root: View {
    let journal: Journal
    @State private var value = 1
    @State private var other = 0

    var body: some View {
        journal.body("root", value)
        journal.writes["value"] = { value = $0 }
        journal.writes["other"] = { other = $0 }
        let modifier = Stateful(journal: journal)
        return Group {
            Marker(name: "a").modifier(modifier).environment(\.probeNumber, 2)
            Marker(name: "b").modifier(modifier).environment(\.probeNumber, 4)
                .modifier(modifier).environment(\.probeNumber, 6)
        }
    }
}

@MainActor
func probe_SwiftUI_Updates_modifier_state_separate_instances(_ r: Recorder) {
    let journal = Journal()
    observe(Root(journal: journal), journal, r, steps: [{ journal.writes["stored:2"]?(8) }, { journal.writes["stored:4"]?(9) }], explicitLayout: true)
}
