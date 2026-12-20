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

private struct Reader: View {
    let journal: Journal
    let name: String
    @Environment(\.isEnabled) private var enabled
    var body: some View {
        journal.counts[name, default: 0] += 1
        journal.events[name] = enabled ? 1 : 0
        return Color.red.frame(width: 52, height: 31).measured(name)
    }
}

@MainActor
func probe_SwiftUI_Appearance_nested_permission_pairs(_ r: Recorder) {
    let journal = Journal()
    observe(r, VStack {
        Reader(journal: journal, name: "ff").disabled(false).disabled(false)
        Reader(journal: journal, name: "ft").disabled(false).disabled(true)
        Reader(journal: journal, name: "tf").disabled(true).disabled(false)
        Reader(journal: journal, name: "tt").disabled(true).disabled(true)
    }, journal: journal)
}
