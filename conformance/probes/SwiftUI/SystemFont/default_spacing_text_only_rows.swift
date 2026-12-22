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
    r.record("frames", journal.frames.mapValues { [$0[1], $0[3]] }, as: .geometry)
    let found = orderedControls(in: host.view)
    r.record("controlCount", found.count)
    for (index, control) in found.enumerated() {
        let rect = control.convert(control.bounds, to: nil)
        r.record("control\(index).class", control is UISwitch ? "switch" : control is UISlider ? "slider" : "segmented")
        r.record("control\(index).frame", [Double(rect.minY), Double(rect.height)], as: .geometry)
    }
}

private struct Rows: View {
    private func text(_ title: String, _ font: Font, _ name: String) -> some View {
        Text(verbatim: title).font(font).measured(name)
    }
    private func row(_ font: Font, _ name: String) -> some View {
        HStack {
            text("Alerts", font, name + ".leading")
            Spacer()
            text("On", font, name + ".trailing")
        }.measured(name)
    }
    var body: some View {
        VStack(spacing: 30) {
            VStack { row(.footnote, "a1"); row(.footnote, "a2") }
            VStack { row(.title, "b1"); row(.title, "b2") }
            VStack { row(.footnote, "c1"); text("Size", .footnote, "c2") }
            VStack { text("Size", .footnote, "d1"); row(.footnote, "d2") }
            VStack { row(.title, "e1"); text("Size", .title, "e2") }
            VStack { row(.footnote, "f1"); Color.red.frame(width: 18, height: 12).measured("f2") }
        }
        .frame(width: 340)
    }
}

@MainActor
func probe_SwiftUI_SystemFont_default_spacing_text_only_rows(_ r: Recorder) {
    observe(r, Rows())
}
