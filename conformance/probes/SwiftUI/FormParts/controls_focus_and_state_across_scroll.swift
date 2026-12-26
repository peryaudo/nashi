// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var down: (@MainActor () -> Void)?
    var up: (@MainActor () -> Void)?
    var close: (@MainActor () -> Void)?
    var change: (@MainActor () -> Void)?
}

@MainActor
private func settle(_ window: UIWindow, _ seconds: TimeInterval) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: seconds)
    window.layoutIfNeeded()
}

// Shows the view in a window of its own, without animations, and restores the previous key window.
@MainActor
private func mounted<V: View>(_ journal: Journal, _ root: V, _ wait: TimeInterval, _ use: (UIWindow) -> Void) {
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US")))
    let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.endEditing(true)
        if let close = journal.close {
            close()
            settle(window, 0.1)
        }
        journal.down = nil
        journal.up = nil
        journal.close = nil
        journal.change = nil
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle(window, wait)
    use(window)
}

private struct Found {
    let kind: String
    let view: UIView
    let cell: UIView?
    let hidden: Bool
    let frame: CGRect
}

// The spinner and the button are looked up by name, so that the probe needs no declaration of them.
@MainActor
private func isNamed(_ view: UIView, _ name: String) -> Bool {
    guard let type = NSClassFromString(name) else { return false }
    return view.isKind(of: type)
}

@MainActor
private func kind(_ view: UIView) -> String? {
    if view is UISlider { return "UISlider" }
    if view is UISwitch { return "UISwitch" }
    if view is UITextField { return "UITextField" }
    if view is UISegmentedControl { return "UISegmentedControl" }
    for name in ["UIActivityIndicatorView", "UIButton"] where isNamed(view, name) { return name }
    return nil
}

// Sorted by class and place: the order of the cells is not what this records.
@MainActor
private func controls(_ window: UIWindow) -> [Found] {
    var found: [Found] = []
    // A cell is the ancestor that stands directly in the list's scroll view.
    func walk(_ view: UIView, _ cell: UIView?, _ hidden: Bool) {
        let cell = cell ?? (view.superview is UIScrollView ? view : nil)
        let hidden = hidden || view.isHidden
        if let name = kind(view) {
            found.append(Found(kind: name, view: view, cell: cell, hidden: hidden,
                               frame: view.convert(view.bounds, to: window)))
            return
        }
        for child in view.subviews { walk(child, cell, hidden) }
    }
    walk(window, nil, false)
    return found.sorted {
        ($0.kind, $0.frame.minY.rounded(), $0.frame.minX.rounded())
            < ($1.kind, $1.frame.minY.rounded(), $1.frame.minX.rounded())
    }
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func state(_ view: UIView) -> String {
    if let slider = view as? UISlider { return String(Int((slider.value * 100).rounded())) }
    if let toggle = view as? UISwitch { return toggle.isOn ? "on" : "off" }
    if let field = view as? UITextField {
        return (field.isSecureTextEntry ? "secure " : "plain ") + (field.text ?? "")
    }
    if let segments = view as? UISegmentedControl { return String(segments.selectedSegmentIndex) }
    return ""
}

private struct Rows: View {
    let journal: Journal
    @State private var volume = 0.3
    @State private var level = 0.7
    @State private var on = false
    @State private var beside = true
    @State private var name = ""
    @State private var other = "text"
    @State private var secret = "pw"
    @State private var hidden = ""
    @State private var choice = 1
    @State private var second = 0

    var body: some View {
        let _ = (journal.change = {
            volume = 0.9
            on = true
            other = "later"
            choice = 0
        })
        TextField("Name", text: $name).id("top")
        Toggle("Switch", isOn: $on)
        Slider(value: $volume)
        HStack {
            Text("Slide")
            Slider(value: $level)
        }
        Toggle(isOn: $beside) { EmptyView() }
        HStack {
            Text("Field")
            TextField("Other", text: $other)
        }
        SecureField("Secret", text: $secret)
        HStack {
            Text("Hidden")
            SecureField("Word", text: $hidden)
        }
        Picker("Choice", selection: $choice) {
            Text("One").tag(0)
            Text("Two").tag(1)
        }
        .pickerStyle(.segmented)
        HStack {
            Text("Second")
            Picker("Second", selection: $second) {
                Text("A").tag(0)
                Text("B").tag(1)
            }
            .pickerStyle(.segmented)
        }
        ProgressView()
        HStack {
            Text("Busy")
            ProgressView()
        }
        ForEach(0..<20) { index in
            Text("Row \(index)")
        }
        Text("Bottom").id("bottom")
    }
}

private struct Scrolled: View {
    let journal: Journal
    let plain: Bool

    var body: some View {
        ScrollViewReader { proxy in
            let _ = (journal.down = { proxy.scrollTo("bottom", anchor: .bottom) })
            let _ = (journal.up = { proxy.scrollTo("top", anchor: .top) })
            Group {
                if plain {
                    List { Rows(journal: journal) }.listStyle(.plain)
                } else {
                    Form { Rows(journal: journal) }
                }
            }
        }
    }
}

@MainActor
private func observe(_ r: Recorder, _ phase: String, _ window: UIWindow, _ field: UITextField?) {
    r.record(phase + "Controls", controls(window).filter { $0.kind != "UIButton" }.map { entry -> [String] in
        [entry.kind, state(entry.view), entry.hidden ? "hidden" : "shown",
         entry.view.isFirstResponder ? "focused" : "not focused"]
    })
    r.record(phase + "SameFieldFocused", field?.isFirstResponder == true)
    r.record(phase + "SameFieldInWindow", field?.window === window)
}

@MainActor
func probe_SwiftUI_FormParts_controls_focus_and_state_across_scroll(_ r: Recorder) {
    for plain in [false, true] {
        let journal = Journal()
        let prefix = plain ? "list" : "form"
        mounted(journal, Scrolled(journal: journal, plain: plain), 0.1) { window in
            let field = controls(window).compactMap { $0.view as? UITextField }.first
            r.record(prefix + "Accepted", field?.becomeFirstResponder() == true)
            settle(window, 0.03)
            observe(r, prefix + "Rest", window, field)
            journal.down?()
            settle(window, 0.08)
            journal.change?()
            settle(window, 0.03)
            observe(r, prefix + "Off", window, field)
            journal.up?()
            settle(window, 0.08)
            observe(r, prefix + "Back", window, field)
        }
    }
}
