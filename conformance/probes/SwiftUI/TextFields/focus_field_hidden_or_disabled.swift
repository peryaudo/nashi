// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

private final class Journal: @unchecked Sendable {
    var text = ""
    var second = ""
    var writes: [String] = []
    var events: [String] = []
    var frames: [String: [Double]] = [:]
    var counts: [String: Int] = [:]
    var set: [String: @MainActor () -> Void] = [:]
    var read: [String: @MainActor () -> String] = [:]

    var binding: Binding<String> {
        Binding(get: { self.text }, set: { value in
            self.writes.append(value)
            self.text = value
        })
    }

    var other: Binding<String> {
        Binding(get: { self.second }, set: { value in
            self.second = value
        })
    }
}

private func coordinates(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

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

    func mount(_ content: some View, settle seconds: Double = 0.08, testFont: Bool = true) {
        let root = content
            .font(testFont ? Font.custom("BIZUDGothic-Regular", fixedSize: 17) : nil)
            .environment(\.locale, Locale(identifier: "en_US"))
        let next = UIHostingController(rootView: root)
        host = next
        window.rootViewController = next
        window.makeKeyAndVisible()
        settle(seconds)
    }

    func settle(_ seconds: Double = 0.08) {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: seconds)
        window.layoutIfNeeded()
    }

    // The text fields and text views of the window, top to bottom and then left to right.
    var fields: [UIView] {
        var found: [UIView] = []
        var pending: [UIView] = [window]
        while let view = pending.popLast() {
            if view is UITextField || view is UITextView {
                found.append(view)
            } else {
                pending.append(contentsOf: view.subviews.reversed())
            }
        }
        return found.sorted { first, second in
            let a = first.convert(first.bounds, to: window)
            let b = second.convert(second.bounds, to: window)
            return (a.minY, a.minX) < (b.minY, b.minX)
        }
    }

    func field(_ index: Int = 0) -> UITextField? {
        let all = fields.compactMap { $0 as? UITextField }
        return index < all.count ? all[index] : nil
    }

    func close() {
        for view in fields { _ = view.resignFirstResponder() }
        ProbeRunLoop.run(for: 0.02)
        window.isHidden = true
        window.rootViewController = nil
        host = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
}

// Class, frame in the window, text, placeholder and responder state of each field.
@MainActor
private func read(_ r: Recorder, _ key: String, _ stage: Stage) {
    let fields = stage.fields
    r.record(key + ".count", fields.count)
    for (index, view) in fields.enumerated() {
        let name = key + "." + String(index)
        r.record(name + ".frame", coordinates(view.convert(view.bounds, to: stage.window)), as: .geometry)
        if let field = view as? UITextField {
            r.record(name + ".class", "UITextField")
            r.record(name + ".text", field.text ?? "<nil>")
            r.record(name + ".placeholder", field.placeholder ?? "<nil>")
            r.record(name + ".secure", field.isSecureTextEntry)
        } else if let area = view as? UITextView {
            r.record(name + ".class", "UITextView")
            r.record(name + ".text", area.text ?? "<nil>")
        }
        r.record(name + ".first", view.isFirstResponder)
    }
}

// Which fields are first responder, in the order of `fields`.
@MainActor
private func responders(_ stage: Stage) -> [Bool] {
    stage.fields.map { $0.isFirstResponder }
}

@MainActor
func probe_SwiftUI_TextFields_focus_field_hidden_or_disabled(_ r: Recorder) {
    let journal = Journal()
    struct Owner: View {
        let journal: Journal
        @State private var mode = 0
        @FocusState private var focused: Bool
        var body: some View {
            journal.set["on"] = { focused = true }
            journal.set["hide"] = { mode = 1 }
            journal.set["disable"] = { mode = 2 }
            journal.set["show"] = { mode = 0 }
            journal.read["state"] = { String(focused) }
            return TextField("Name", text: journal.binding)
                .focused($focused)
                .opacity(mode == 1 ? 0 : 1)
                .disabled(mode == 2)
        }
    }
    let stage = Stage()
    defer { stage.close() }
    stage.mount(Owner(journal: journal))
    for step in ["hide", "disable"] {
        journal.set["show"]?()
        stage.settle()
        journal.set["on"]?()
        stage.settle()
        r.record(step + ".before", journal.read["state"]?() ?? "<none>")
        journal.set[step]?()
        stage.settle()
        r.record(step + ".state", journal.read["state"]?() ?? "<none>")
        r.record(step + ".first", responders(stage))
    }
}
