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
private final class Control {
    var advance: (() -> Void)?
}

private struct Changing: View {
    let control: Control
    @State private var step = 0

    var body: some View {
        control.advance = { step += 1 }
        return VStack {
            Toggle(isOn: .constant(true)) { Text("Switch") }
                .accessibilityLabel("Step \(step)")
                .accessibilityValue(step == 1 ? "odd" : "even")
                .accessibilityAddTraits(step == 1 ? .isSelected : [])
            Slider(value: .constant(0.5))
                .accessibilityHidden(step == 1)
            Text("Shown \(step)").accessibilityLabel("Text \(step)")
        }
        .frame(width: 260)
    }
}

@MainActor
func probe_SwiftUI_AccessibilityModifiers_state_dependent_writes(_ r: Recorder) {
    let stage = Stage()
    defer { stage.close() }
    let control = Control()
    stage.mount(Changing(control: control))
    stage.read(r, "initial")
    control.advance?()
    stage.settle()
    stage.read(r, "once")
    control.advance?()
    stage.settle()
    stage.read(r, "twice")
}
