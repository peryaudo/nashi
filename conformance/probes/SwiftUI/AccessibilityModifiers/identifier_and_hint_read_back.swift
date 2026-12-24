// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
private final class Stage {
    let window = UIWindow(frame: UIScreen.main.bounds)
    private let original: UIWindow?
    private let animations = UIView.areAnimationsEnabled
    private(set) var host: UIViewController?

    init() {
        let keys = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
        original = keys.count == 1 ? keys.first : nil
        UIView.setAnimationsEnabled(false)
    }

    func mount(_ content: some View, settle seconds: Double = 0.05) {
        let next = UIHostingController(rootView: content.environment(\.locale, Locale(identifier: "en_US")))
        host = next
        window.rootViewController = next
        window.makeKeyAndVisible()
        settle(seconds)
    }

    func settle(_ seconds: Double = 0.05) {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: seconds)
        window.layoutIfNeeded()
    }

    func close() {
        window.isHidden = true
        window.rootViewController = nil
        host = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }

    // Records every view that is tagged, is an element, or holds a label, value, trait or element list.
    func read(_ r: Recorder, _ key: String) {
        var entries: [String] = []
        var frames: [[Double]] = []
        var elementFrames: [[Double]] = []
        var pending: [UIView] = host.map { [$0.view as UIView] } ?? []
        while let view = pending.popLast() {
            pending.append(contentsOf: view.subviews.reversed())
            let element = view.isAccessibilityElement
            let label: String? = view.accessibilityLabel
            let value: String? = view.accessibilityValue
            let traits = UInt64(view.accessibilityTraits.rawValue)
            let listed = view.accessibilityElements?.count ?? 0
            if view.tag == 0 && !element && label == nil && value == nil && traits == 0 && listed == 0 { continue }
            let name: String
            if view.tag != 0 {
                name = "tag" + String(view.tag)
            } else if view is UISwitch {
                name = "switch"
            } else if view is UISlider {
                name = "slider"
            } else if view is UILabel {
                name = "label"
            } else if view is UIImageView {
                name = "image"
            } else {
                name = "other"
            }
            var text = name + " element=" + String(element)
            text += " label=" + (label.map { "'" + $0 + "'" } ?? "nil")
            text += " value=" + (value.map { "'" + $0 + "'" } ?? "nil")
            text += " traits=" + String(traits) + " listed=" + String(listed)
            entries.append(text)
            let inWindow = view.convert(view.bounds, to: window)
            frames.append([Double(inWindow.minX), Double(inWindow.minY), Double(inWindow.width), Double(inWindow.height)])
            let own = view.accessibilityFrame
            elementFrames.append([Double(own.minX), Double(own.minY), Double(own.width), Double(own.height)])
        }
        r.record(key + ".entries", entries)
        if !frames.isEmpty {
            r.record(key + ".frames", frames, as: .geometry)
            r.record(key + ".elementFrames", elementFrames, as: .geometry)
        }
    }

    func tree(_ r: Recorder, _ key: String) {
        if let view = host?.view { r.snapshotCurrent(key + ".tree", view) }
    }
}

@MainActor
func probe_SwiftUI_AccessibilityModifiers_identifier_and_hint_read_back(_ r: Recorder) {
    let stage = Stage()
    defer { stage.close() }
    let cases: [(String, AnyView)] = [
        ("leaf", AnyView(Slider(value: .constant(0.5)).accessibilityIdentifier("leaf-id").accessibilityHint("leaf hint").frame(width: 260))),
        ("twice", AnyView(Slider(value: .constant(0.5)).accessibilityIdentifier("inner-id").accessibilityIdentifier("outer-id").frame(width: 260))),
        ("stack", AnyView(VStack {
            Toggle(isOn: .constant(true)) { Text("first") }
            Slider(value: .constant(0.5)).accessibilityIdentifier("own-id")
        }.accessibilityIdentifier("stack-id").accessibilityHint("stack hint").frame(width: 260))),
        ("unmodified", AnyView(Slider(value: .constant(0.5)).frame(width: 260)))
    ]
    for (key, content) in cases {
        stage.mount(content)
        var pending: [UIView] = stage.host.map { [$0.view as UIView] } ?? []
        var readings: [String] = []
        while let view = pending.popLast() {
            pending.append(contentsOf: view.subviews.reversed())
            let identified: any UIAccessibilityIdentification = view
            let identifier: String? = identified.accessibilityIdentifier
            let hint: String? = view.accessibilityHint
            if (identifier ?? "").isEmpty && hint == nil && !(view is UISwitch) && !(view is UISlider) { continue }
            var text = view is UISwitch ? "switch" : view is UISlider ? "slider" : "other"
            text += " identifier=" + (identifier.map { "'" + $0 + "'" } ?? "nil")
            text += " hint=" + (hint.map { "'" + $0 + "'" } ?? "nil")
            readings.append(text)
        }
        r.record(key, readings)
    }
}
