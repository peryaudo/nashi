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

private extension View {
    func measured(_ name: String) -> some View {
        background {
            GeometryReader { proxy in
                let rect = proxy.frame(in: .global)
                Color.clear.preference(key: Frames.self, value: [name: [
                    Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
                ]])
            }
        }
    }
}

@MainActor
private final class Journal {
    var frames: [String: [Double]] = [:]
}

@MainActor
private func controls(in view: UIView) -> [UIView] {
    if view is UISwitch || view is UISlider || view is UISegmentedControl { return [view] }
    return view.subviews.flatMap { controls(in: $0) }
}

@MainActor
private func orderedControls(in view: UIView) -> [UIView] {
    controls(in: view).sorted { first, second in
        let a = first.convert(first.bounds, to: nil)
        let b = second.convert(second.bounds, to: nil)
        return (a.minY, a.minX) < (b.minY, b.minX)
    }
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ root: V) {
    let journal = Journal()
    let host = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.3)
    window.layoutIfNeeded()
    r.record("frames", journal.frames, as: .geometry)
    let found = orderedControls(in: host.view)
    r.record("controlCount", found.count)
    for (index, control) in found.enumerated() {
        let rect = control.convert(control.bounds, to: nil)
        r.record("control\(index).class", control is UISwitch ? "switch" : control is UISlider ? "slider" : "segmented")
        r.record("control\(index).frame", [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)], as: .geometry)
    }
}

private struct Pairs: View {
    private func label(_ title: String, _ name: String) -> some View {
        Text(verbatim: title).font(Font.footnote).lineLimit(1).measured(name)
    }
    private func textRow(_ title: String, _ name: String) -> some View {
        HStack {
            label(title, name + ".label")
            Spacer()
            Slider(value: .constant(Double(0.5)), in: 0...1).measured(name + ".control")
        }.measured(name)
    }
    private func plainToggle(_ name: String) -> some View {
        Toggle(isOn: .constant(false)) {
            Color.red.frame(width: 18, height: 12).measured(name + ".label")
        }.measured(name)
    }
    private func textToggle(_ title: String, _ name: String) -> some View {
        Toggle(isOn: .constant(false)) { label(title, name + ".label") }.measured(name)
    }
    var body: some View {
        VStack(spacing: 30) {
            VStack { textToggle("Alerts", "a1"); plainToggle("a2") }
            VStack { textRow("Size", "b1"); textRow("Speed", "b2") }
            VStack {
                textRow("Depth", "c1")
                Slider(value: .constant(Double(0.25)), in: 0...1).measured("c2")
            }
            VStack {
                Slider(value: .constant(Double(0.25)), in: 0...1).measured("d1")
                textToggle("Sound", "d2")
            }
            VStack { textRow("Size", "e1"); textToggle("Alerts", "e2") }
        }
        .frame(width: 340)
    }
}

@MainActor
func probe_SwiftUI_SystemFont_default_spacing_pairs_footnote(_ r: Recorder) {
    observe(r, Pairs())
}
