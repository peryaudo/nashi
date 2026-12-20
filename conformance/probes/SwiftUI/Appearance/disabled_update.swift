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
    var frames: [String: [Double]] = [:]
    var counts: [String: Int] = [:]
    var advance: (() -> Void)?
    var events: [String: Int] = [:]
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [name: [
                Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height),
                Double(proxy.size.width), Double(proxy.size.height)
            ]])
        }
    }
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) { Marker(name: name) }
    }
}

private struct Counted<Content: View>: View {
    let journal: Journal
    let name: String
    let content: Content
    var body: some View {
        journal.counts[name, default: 0] += 1
        return content
    }
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ root: V, label: String = "initial",
                              journal: Journal = Journal(), advance: Bool = false,
                              resize: CGSize? = nil, fit: CGSize? = nil, settle: Double = 0.05) {
    let host = UIHostingController(rootView: Counted(journal: journal, name: "root", content: root)
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        journal.advance = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    func capture(_ phase: String) {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: phase == label ? 0.05 : settle)
        r.record(phase + "Counts", journal.counts)
        r.record(phase + "Events", journal.events)
        if journal.frames.isEmpty { r.record(phase + "Frames", journal.frames) }
        else { r.record(phase + "Frames", journal.frames, as: .geometry) }
        r.snapshotCurrent(phase + "Tree", host.view)
    }
    capture(label)
    if let fit {
        let size = host.sizeThatFits(in: fit)
        r.record(label + "Fit", [Double(size.width), Double(size.height)], as: .geometry)
    }
    if advance {
        journal.advance?()
        capture(label + "Changed")
        if settle < 0.25 {
            journal.advance?()
            capture(label + "Again")
        }
    }
    if let resize {
        window.frame.size = resize
        capture(label + "Resized")
    }
}


private struct Leaf: View {
    let journal: Journal
    let name: String
    let input: Int
    @State private var number = 0
    var body: some View {
        journal.counts[name, default: 0] += 1
        return Color.red.frame(width: CGFloat(40 + number), height: CGFloat(24 + input))
            .measured(name)
            .onAppear {
                journal.events[name + "Appear", default: 0] += 1
                if number == 0 { number = 5 }
            }
            .onDisappear { journal.events[name + "Disappear", default: 0] += 1 }
    }
}
private struct EnabledLeaf: View {
    let journal: Journal
    @Environment(\.isEnabled) private var enabled
    @State private var number = 0
    var body: some View {
        journal.counts["enabled", default: 0] += 1
        journal.events["enabled"] = enabled ? 1 : 0
        return Color(UIColor.green).frame(width: CGFloat(20 + number), height: 20).measured("enabled")
            .onAppear { if number == 0 { number = 6 } }
    }
}
private struct Root: View {
    let journal: Journal
    @State private var step = 0
    var body: some View {
        journal.counts["owner", default: 0] += 1
        journal.advance = { step += 1 }
        return VStack(spacing: 7) {
            VStack { Leaf(journal: journal, name: "front", input: 0); EnabledLeaf(journal: journal) }.disabled(step == 1)
            Color(UIColor.blue).frame(width: 18, height: 13).measured("neighbor")
        }.measured("stack")
    }
}

@MainActor
func probe_SwiftUI_Appearance_disabled_update(_ r: Recorder) {
    let journal = Journal()
    observe(r, Root(journal: journal), journal: journal, advance: true, settle: 0.05)
}
