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

private struct Panel: View {
    var body: some View {
        VStack {
            Group {
                Toggle(isOn: .constant(false)) {
                    Text(verbatim: "Show details").font(Font.footnote.bold()).measured("label1")
                }.measured("row1")
                HStack {
                    Text(verbatim: "Layout").font(Font.footnote.bold()).measured("label2")
                    Spacer(minLength: 8)
                    Picker("Mode", selection: .constant(1)) {
                        Text("One").tag(0)
                        Text("Two").tag(1)
                    }.pickerStyle(.segmented).measured("picker")
                }.measured("row2")
                HStack {
                    Text(verbatim: "Zoom").font(Font.footnote.bold()).measured("label3")
                    Spacer()
                    Slider(value: .constant(Double(0.5)), in: 0...1).measured("slider")
                }.measured("row3")
                Toggle(isOn: .constant(true)) {
                    Text(verbatim: "Keep awake").font(Font.footnote.bold()).measured("label4")
                }.measured("row4")
                Toggle(isOn: .constant(false)) {
                    Text(verbatim: "Reduce motion").font(Font.footnote.bold()).measured("label5")
                }.measured("row5")
            }
            .padding(.horizontal, 8)
        }
        .measured("stack")
    }
}

@MainActor
func probe_SwiftUI_SystemFont_panel_rows_default_spacing_overlay(_ r: Recorder) {
    observe(r, Color.red.frame(width: 44, height: 44).measured("base").overlay(Panel().frame(width: 360), alignment: .bottomTrailing).frame(width: 360, alignment: .trailing))
}
