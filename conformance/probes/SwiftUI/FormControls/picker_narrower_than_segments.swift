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
        var parts: [String: [Double]] = [:]
        var number = 0
        func visit(_ view: UIView) {
            for child in view.subviews {
                if type(of: child) == UIView.self || type(of: child) == UIImageView.self {
                    let rect = child.convert(child.bounds, to: control)
                    parts[String(format: "%02d", number)] = [
                        Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height),
                        child.isHidden ? 1 : 0, Double(child.alpha)
                    ]
                    number += 1
                }
                visit(child)
            }
        }
        visit(control)
        let size = control.bounds.size
        r.record("control\(index).size", [Double(size.width), Double(size.height)], as: .geometry)
        if parts.isEmpty { r.record("control\(index).parts", parts) }
        else { r.record("control\(index).parts", parts, as: .geometry) }
    }
}

private struct Narrow: View {
    var body: some View {
        VStack(spacing: 20) {
            ForEach([6.0, 10.0], id: \.self) { width in
                Picker("Two", selection: .constant(1)) {
                    Text("A").tag(0); Text("B").tag(1)
                }.pickerStyle(.segmented).frame(width: CGFloat(width))
                Picker("Three", selection: .constant(1)) {
                    Text("A").tag(0); Text("B").tag(1); Text("C").tag(2)
                }.pickerStyle(.segmented).frame(width: CGFloat(width))
            }
        }
    }
}

@MainActor
func probe_SwiftUI_FormControls_picker_narrower_than_segments(_ r: Recorder) {
    observe(r, Narrow())
}
