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
    r.snapshotCurrent("hierarchy", host.view)
    let found = orderedControls(in: host.view)
    r.record("controlCount", found.count)
    for (index, control) in found.enumerated() {
        r.record("control\(index).class", control is UISwitch ? "switch" : control is UISlider ? "slider" : "segmented")
        r.record("control\(index).alpha", Double(control.alpha))
        r.record("control\(index).superviewAlpha", Double(control.superview?.alpha ?? -1))
    }
}

private struct Stack: View {
    var body: some View {
        VStack {
        Toggle(isOn: .constant(true)) { Color.red.frame(width: 18, height: 12) }
        Picker("Choice", selection: .constant(1)) { Text("A").tag(0); Text("B").tag(1) }.pickerStyle(.segmented)
        Slider(value: .constant(Double(0.25)), in: 0...1)
        }
        .frame(width: 260)
    }
}

@MainActor
func probe_SwiftUI_FormControls_opacity_zero_then_animation_controls(_ r: Recorder) {
    observe(r, Stack().opacity(0).animation(.default))
}
