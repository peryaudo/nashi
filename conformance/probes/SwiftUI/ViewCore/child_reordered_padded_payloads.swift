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

private struct Child<P: Payload>: View {
    let name: String
    let journal: Journal
    let payload: P
    var body: some View {
        journal.note(name, payload.flag ? 1 : 0)
        let display = String(payload.flag) + ":" + payload.text
        journal.displays[name] = display
        return Marker(name: name + ":" + display)
    }
}

private struct Root: View {
    let journal: Journal
    let flagFirst = FlagFirst(flag: false, text: "red")
    let textFirst = TextFirst(flag: false, text: "red")
    let flagCodeText = FlagCodeText(flag: false, text: "red")
    let textCodeFlag = TextCodeFlag(flag: false, text: "red")
    @State private var unrelated = 0
    @State private var flag = false
    @State private var alternate = false

    var body: some View {
        journal.note("owner", unrelated)
        journal.changes["unrelated"] = { unrelated = $0 }
        journal.changes["flag"] = { flag = $0 != 0 }
        journal.changes["text"] = { alternate = $0 != 0 }
        let text = alternate ? "blue" : "red"
        return Group {
            Child(name: "flagFirstStored", journal: journal, payload: flagFirst)
            Child(name: "flagFirstRebuilt", journal: journal, payload: FlagFirst(flag: flag, text: text))
            Child(name: "textFirstStored", journal: journal, payload: textFirst)
            Child(name: "textFirstRebuilt", journal: journal, payload: TextFirst(flag: flag, text: text))
            Child(name: "flagCodeTextStored", journal: journal, payload: flagCodeText)
            Child(name: "flagCodeTextRebuilt", journal: journal, payload: FlagCodeText(flag: flag, text: text))
            Child(name: "textCodeFlagStored", journal: journal, payload: textCodeFlag)
            Child(name: "textCodeFlagRebuilt", journal: journal, payload: TextCodeFlag(flag: flag, text: text))
        }
    }
}

@MainActor
func probe_SwiftUI_ViewCore_child_reordered_padded_payloads(_ r: Recorder) {
    recordLayouts(r)
    let journal = Journal()
    observe(Root(journal: journal), journal, r, steps: [
        { journal.changes["unrelated"]?(1) },
        { journal.changes["unrelated"]?(2) },
        { journal.changes["unrelated"]?(3) },
        { journal.changes["flag"]?(1) },
        { journal.changes["text"]?(1) }
    ])
}
