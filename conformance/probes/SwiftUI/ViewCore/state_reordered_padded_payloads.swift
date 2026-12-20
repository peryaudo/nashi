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

private protocol Payload: Equatable {
    var flag: Bool { get }
    var text: String { get }
    init(flag: Bool, text: String)
}

private struct FlagFirst: Payload {
    let flag: Bool
    let text: String
}

private struct TextFirst: Payload {
    let text: String
    let flag: Bool

    init(flag: Bool, text: String) {
        self.text = text
        self.flag = flag
    }
}

private struct FlagCodeText: Payload {
    let flag: Bool
    let code: UInt16 = 5
    let text: String
}

private struct TextCodeFlag: Payload {
    let text: String
    let code: UInt16 = 5
    let flag: Bool

    init(flag: Bool, text: String) {
        self.text = text
        self.flag = flag
    }
}

private func layout<P>(_: P.Type, flag: KeyPath<P, Bool>, text: KeyPath<P, String>) -> [Int] {
    [MemoryLayout<P>.size, MemoryLayout<P>.stride, MemoryLayout<P>.alignment,
     MemoryLayout<P>.offset(of: flag) ?? -1, MemoryLayout<P>.offset(of: text) ?? -1]
}

@MainActor
private func recordLayouts(_ r: Recorder) {
    r.record("layouts", [
        "flagFirst": layout(FlagFirst.self, flag: \.flag, text: \.text),
        "textFirst": layout(TextFirst.self, flag: \.flag, text: \.text),
        "flagCodeText": layout(FlagCodeText.self, flag: \.flag, text: \.text),
        "textCodeFlag": layout(TextCodeFlag.self, flag: \.flag, text: \.text)
    ])
    r.record("codeOffsets", [
        MemoryLayout<FlagCodeText>.offset(of: \.code) ?? -1,
        MemoryLayout<TextCodeFlag>.offset(of: \.code) ?? -1
    ])
}

private struct StateChild<P: Payload>: View {
    let name: String
    let journal: Journal
    let initial: P
    let reuse: Bool
    @State private var payload: P

    init(name: String, journal: Journal, initial: P, reuse: Bool) {
        self.name = name
        self.journal = journal
        self.initial = initial
        self.reuse = reuse
        _payload = State(wrappedValue: initial)
    }

    var body: some View {
        journal.note(name, payload.flag ? 1 : 0)
        let display = String(payload.flag) + ":" + payload.text
        journal.displays[name] = display
        journal.changes[name] = { step in
            if step == 0 {
                payload = reuse ? initial : P(flag: false, text: "red")
            } else {
                payload = P(flag: true, text: step == 1 ? "red" : "blue")
            }
            journal.displays[name + "AfterWrite"] = String(payload.flag) + ":" + payload.text
        }
        return Marker(name: name + ":" + display)
    }
}

@MainActor
func probe_SwiftUI_ViewCore_state_reordered_padded_payloads(_ r: Recorder) {
    recordLayouts(r)
    let journal = Journal()
    let flagFirst = FlagFirst(flag: false, text: "red")
    let textFirst = TextFirst(flag: false, text: "red")
    let flagCodeText = FlagCodeText(flag: false, text: "red")
    let textCodeFlag = TextCodeFlag(flag: false, text: "red")
    let names = ["flagFirstStored", "flagFirstRebuilt", "textFirstStored", "textFirstRebuilt",
                 "flagCodeTextStored", "flagCodeTextRebuilt", "textCodeFlagStored", "textCodeFlagRebuilt"]
    observe(Group {
        StateChild(name: names[0], journal: journal, initial: flagFirst, reuse: true)
        StateChild(name: names[1], journal: journal, initial: flagFirst, reuse: false)
        StateChild(name: names[2], journal: journal, initial: textFirst, reuse: true)
        StateChild(name: names[3], journal: journal, initial: textFirst, reuse: false)
        StateChild(name: names[4], journal: journal, initial: flagCodeText, reuse: true)
        StateChild(name: names[5], journal: journal, initial: flagCodeText, reuse: false)
        StateChild(name: names[6], journal: journal, initial: textCodeFlag, reuse: true)
        StateChild(name: names[7], journal: journal, initial: textCodeFlag, reuse: false)
    }, journal, r, steps: [0, 0, 0, 1, 2].map { step in
        { for name in names { journal.changes[name]?(step) } }
    })
}
