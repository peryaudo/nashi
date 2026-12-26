// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal {
    var frames: [String: CGRect] = [:]
    var advance: ((ControlSize) -> Void)?
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) {
            GeometryReader { proxy in
                Color.clear.preference(key: Frames.self, value: [name: proxy.frame(in: .global)])
            }
        }
    }
}

private let sizes: [(String, ControlSize)] = [("mini", .mini), ("small", .small), ("regular", .regular),
                                              ("large", .large), ("extraLarge", .extraLarge)]
private let styles: [(String, UIUserInterfaceStyle)] = [("light", .light), ("dark", .dark)]

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
}

// Shows the root in a key window of the given style, with animations off, and restores the state.
@MainActor
private func present<V: View>(_ root: V, style: UIUserInterfaceStyle, journal: Journal,
                              use: (UIWindow) -> Void) {
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = style
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        journal.advance = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle(window)
    use(window)
}

private func box(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func recordFrames(_ r: Recorder, _ key: String, _ frames: [String: CGRect]) {
    let values = frames.mapValues(box)
    if values.isEmpty { r.record(key, values) } else { r.record(key, values, as: .geometry) }
}

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

// The shown views of one class in the window, from top to bottom and leading to trailing.
@MainActor
private func views<T: UIView>(_ type: T.Type, _ window: UIWindow) -> [T] {
    descendants(window).compactMap { $0 as? T }
        .sorted {
            let a = $0.convert($0.bounds, to: window), b = $1.convert($1.bounds, to: window)
            return (a.minY, a.minX) < (b.minY, b.minX)
        }
}

private func number(_ value: CGFloat) -> Any {
    value.isFinite ? (Double(value) * 1_000_000).rounded() / 1_000_000 : "notFinite"
}

// Window frame, bounds, transform, corner radius, alpha and visibility of one view.
@MainActor
private func describe(_ r: Recorder, _ key: String, _ view: UIView, _ window: UIWindow) {
    let frame = view.convert(view.bounds, to: window)
    r.record(key + "Frame", box(frame), as: .geometry)
    r.record(key + "Bounds", box(view.bounds), as: .geometry)
    let t = view.transform
    r.record(key + "Transform", [number(t.a), number(t.b), number(t.c), number(t.d)])
    r.record(key + "Layer", [number(view.layer.cornerRadius), number(view.alpha), view.isHidden ? 1 : 0] as [Any])
}

// The control and the views below it whose class is exactly UIView or UIImageView.
@MainActor
private func describeTree(_ r: Recorder, _ key: String, _ control: UIView, _ window: UIWindow) {
    describe(r, key, control, window)
    let parts = descendants(control).dropFirst().filter {
        type(of: $0) == UIView.self || type(of: $0) == UIImageView.self
    }
    r.record(key + "PartCount", parts.count)
    for (index, part) in parts.enumerated() {
        describe(r, key + "Part" + String(index), part, window)
    }
}

private struct Controls: View {
    var body: some View {
        VStack {
            ProgressView().measured("spinner")
            Toggle(isOn: .constant(true)) { Color.red.frame(width: 20, height: 10) }.measured("toggle")
            Slider(value: .constant(0.25)).measured("slider")
            Picker("Choice", selection: .constant(0)) {
                Text("A").tag(0)
                Text("B").tag(1)
            }.pickerStyle(.segmented).measured("picker")
            Button(action: {}) { Color.red.frame(width: 40, height: 14) }.buttonStyle(.bordered).measured("button")
        }.frame(width: 300).measured("group")
    }
}

@MainActor
private func recordControls(_ r: Recorder, _ key: String, _ journal: Journal, _ window: UIWindow) {
    recordFrames(r, key + "Frames", journal.frames)
    let found: [(String, [UIView])] = [("Switch", views(UISwitch.self, window)),
                                       ("Slider", views(UISlider.self, window)),
                                       ("Segmented", views(UISegmentedControl.self, window))]
    for (name, list) in found {
        r.record(key + name + "Count", list.count)
        for (index, view) in list.enumerated() {
            describe(r, key + name + String(index), view, window)
        }
    }
}

// Of two sizes, one inside the other, on each of the four controls.
@MainActor
func probe_SwiftUI_FormControls_control_size_nested(_ r: Recorder) {
    let chosen: [(String, ControlSize, ControlSize)] = [("miniInLarge", .mini, .large),
                                                        ("regularInSmall", .regular, .small)]
    for (styleName, style) in styles {
        for (name, inner, outer) in chosen {
            let journal = Journal()
            let root = VStack {
                ProgressView().controlSize(inner).measured("spinner")
                Toggle(isOn: .constant(true)) { Color.red.frame(width: 20, height: 10) }
                    .controlSize(inner).measured("toggle")
                Slider(value: .constant(0.25)).controlSize(inner).measured("slider")
                Picker("Choice", selection: .constant(0)) {
                    Text("A").tag(0)
                    Text("B").tag(1)
                }.pickerStyle(.segmented).controlSize(inner).measured("picker")
            }.frame(width: 300).measured("group").controlSize(outer)
            present(root, style: style, journal: journal) { window in
                recordControls(r, styleName + "_" + name, journal, window)
            }
        }
    }
}
