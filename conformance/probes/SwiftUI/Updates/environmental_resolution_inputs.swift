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
private struct Resolved: ViewModifier {
    let journal: Journal
    let input: Int
    @State private var stored: Int

    nonisolated init(journal: Journal, input: Int) {
        self.journal = journal
        self.input = input
        self._stored = State(wrappedValue: 0)
    }

    func body(content: Content) -> some View {
        journal.body("resolved", input)
        journal.writes["stored"] = { stored = $0 }
        return Group {
            content.environment(\.probeOther, input)
            Marker(name: "resolved:" + String(input) + ":" + String(stored))
        }
    }
}
private struct Resolver: EnvironmentalModifier {
    let journal: Journal
    let input: Int
    nonisolated func resolve(in environment: EnvironmentValues) -> Resolved {
        let number = environment.probeNumber
        journal.event("resolve:" + String(number) + ":" + String(input))
        return Resolved(journal: journal, input: number + input)
    }
}
private struct Reader: View {
    let journal: Journal
    @Environment(\.probeOther) private var number
    var body: some View {
        journal.body("reader", number)
        return Marker(name: "reader:" + String(number))
    }
}
private struct Root: View {
    let journal: Journal
    @State private var value = 1
    @State private var other = 0
    @State private var unused = 0
    @State private var unrelated = 0
    var body: some View {
        journal.body("root", unrelated)
        journal.writes["value"] = { value = $0 }
        journal.writes["other"] = { other = $0 }
        journal.writes["unused"] = { unused = $0 }
        journal.writes["unrelated"] = { unrelated = $0 }
        return Reader(journal: journal).modifier(Resolver(journal: journal, input: value))
            .environment(\.probeNumber, other).environment(\.probeOther, unused)
    }
}

@MainActor
func probe_SwiftUI_Updates_environmental_resolution_inputs(_ r: Recorder) {
    let journal = Journal()
    observe(Root(journal: journal), journal, r, steps: [{ journal.writes["unrelated"]?(1) }, { journal.writes["other"]?(4) },
        { journal.writes["value"]?(7) },
        { journal.writes["unused"]?(8) },
        { journal.writes["stored"]?(9) },
        { journal.writes["other"]?(5) }], explicitLayout: true)
}
