// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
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
    var advance: ((Int) -> Void)?
    var writes: [String] = []
    var model: String = ""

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
private func observe<V: View>(_ r: Recorder, _ root: V, journal: Journal = Journal(),
                              steps: Int = 0, fit: Bool = false, snapshot: Bool = false) {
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
    for step in 0...steps {
        if step > 0 { journal.advance?(step) }
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        let phase = "phase" + String(step)
        if snapshot {
            r.snapshotCurrent(phase + "Tree", host.view)
        } else {
            r.record(phase + "Counts", journal.counts)
            if journal.frames.isEmpty { r.record(phase + "Frames", journal.frames) }
            else { r.record(phase + "Frames", journal.frames, as: .geometry) }
        }
    }
    if fit {
        let size = host.sizeThatFits(in: CGSize(width: CGFloat.infinity, height: CGFloat.infinity))
        r.record("ideal", [Double(size.width), Double(size.height)], as: .geometry)
    }
}


@MainActor
func probe_SwiftUI_FormControls_picker_label_extent(_ r: Recorder) {
    observe(r, VStack { Picker("A", selection: .constant(20)) { Text("A").tag(10); Text("Longer").tag(20); Text("C").tag(30) }.pickerStyle(SegmentedPickerStyle()).measured("short"); Picker("A much longer label", selection: .constant(20)) { Text("A").tag(10); Text("Longer").tag(20); Text("C").tag(30) }.pickerStyle(SegmentedPickerStyle()).measured("long"); Picker("", selection: .constant(20)) { Text("A").tag(10); Text("Longer").tag(20); Text("C").tag(30) }.pickerStyle(SegmentedPickerStyle()).measured("empty") }.frame(width: 240))
}
