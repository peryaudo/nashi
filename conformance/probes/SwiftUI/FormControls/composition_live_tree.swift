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
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ root: V, journal: Journal = Journal(),
                              steps: Int = 0, fit: Bool = false, snapshot: Bool = false,
                              values: Bool = false) {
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
        if values {
            let views = descendants(host.view)
            r.record(phase + "Switches", views.compactMap { ($0 as? UISwitch)?.isOn })
            r.record(phase + "Sliders", views.compactMap { view -> [Double]? in
                guard let slider = view as? UISlider else { return nil }
                return [Double(slider.value), Double(slider.minimumValue), Double(slider.maximumValue)]
            })
            r.record(phase + "Segments", views.compactMap { view -> [String: Any]? in
                guard let picker = view as? UISegmentedControl else { return nil }
                return ["index": picker.selectedSegmentIndex, "count": picker.numberOfSegments,
                        "titles": (0..<picker.numberOfSegments).map { picker.titleForSegment(at: $0) as Any? ?? NSNull() }]
            })
            r.record(phase + "Writes", journal.writes)
            r.record(phase + "Model", journal.model)
        }
    }
    if fit {
        let size = host.sizeThatFits(in: CGSize(width: CGFloat.infinity, height: CGFloat.infinity))
        r.record("ideal", [Double(size.width), Double(size.height)], as: .geometry)
    }
}


private struct Form: View {
    let journal: Journal
    @State private var enabled = false
    @State private var amount = 0.25
    @State private var choice = 10
    var body: some View {
        journal.counts["owner", default: 0] += 1
        journal.model = String(enabled) + "," + String(amount) + "," + String(choice)
        return VStack {
            Toggle(isOn: $enabled) { Color.red.frame(width: 20, height: 14).measured("label") }.measured("toggle")
            Divider().measured("firstDivider")
            Slider(value: $amount, in: 0...1).measured("slider")
            Divider().measured("secondDivider")
            Picker("Choice", selection: $choice) {
                Text("A").tag(10)
                Text("B").tag(20)
            }.pickerStyle(.segmented).measured("picker")
            ProgressView().measured("progress")
        }.progressViewStyle(CircularProgressViewStyle()).padding(12).frame(width: 260)
        .onAppear {
            journal.advance = { step in
                switch step {
                case 1: enabled = true
                case 2: amount = 0.75
                case 3: choice = 20
                default: enabled = false
                }
            }
        }
    }
}

@MainActor
func probe_SwiftUI_FormControls_composition_live_tree(_ r: Recorder) {
    let journal = Journal()
    observe(r, Form(journal: journal), journal: journal, steps: 4, snapshot: true)
}
