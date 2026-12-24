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

private func components(_ color: UIColor?) -> [Double] {
    guard let color else { return [] }
    var red: CGFloat = -1, green: CGFloat = -1, blue: CGFloat = -1, alpha: CGFloat = -1
    _ = color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    return [Double(red), Double(green), Double(blue), Double(alpha)]
}

@MainActor
private func look(_ r: Recorder, _ key: String, _ stage: Stage) {
    let fields = stage.fields.compactMap { $0 as? UITextField }
    r.record(key + ".styles", fields.map { $0.borderStyle.rawValue })
    r.record(key + ".pointSizes", fields.map { Double($0.font?.pointSize ?? -1) })
    r.record(key + ".colors", fields.map { components($0.textColor?.resolvedColor(with: $0.traitCollection)) }, as: .color)
    r.record(key + ".alignments", fields.map { $0.textAlignment.rawValue })
}

// The keyboard notifications, each with the height of its end frame.
@MainActor
private final class Keyboard {
    private final class Log: @unchecked Sendable {
        var entries: [String] = []
        var heights: [Double] = []
    }
    private let log = Log()
    private var tokens: [any NSObjectProtocol] = []

    init() {
        let names = [
            ("willShow", UIResponder.keyboardWillShowNotification),
            ("didShow", UIResponder.keyboardDidShowNotification),
            ("willHide", UIResponder.keyboardWillHideNotification),
            ("didHide", UIResponder.keyboardDidHideNotification),
        ]
        let log = self.log
        for (label, notification) in names {
            tokens.append(NotificationCenter.default.addObserver(forName: notification, object: nil, queue: nil) { note in
                let value = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue
                log.entries.append(label)
                log.heights.append(value.map { Double($0.cgRectValue.height) } ?? -1)
            })
        }
    }

    // Records which kinds arrived since the last record, and clears them.
    func record(_ r: Recorder, _ key: String) {
        let kinds = ["willShow", "didShow", "willHide", "didHide"]
        r.record(key + ".shown", kinds.map { log.entries.contains($0) })
        let heights = zip(log.entries, log.heights).filter { $0.0 == "willShow" }.map { $0.1 }
        if let height = heights.last { r.record(key + ".height", height, as: .geometry) }
        log.entries = []
        log.heights = []
    }

    func close() {
        tokens.forEach { NotificationCenter.default.removeObserver($0) }
        tokens = []
    }
}

private struct Listed: View {
    let journal: Journal
    @FocusState private var focused: Bool
    var body: some View {
        journal.set["on"] = { focused = true }
        journal.read["state"] = { String(focused) }
        return List {
            TextField("Typed", text: journal.binding).focused($focused)
            Text("Below")
        }
    }
}

@MainActor
func probe_SwiftUI_TextFields_styles_in_list(_ r: Recorder) {
    let journal = Journal()
    let stage = Stage()
    defer { stage.close() }
    stage.mount(List {
        TextField("Auto", text: journal.binding)
        TextField("Plain", text: journal.binding).textFieldStyle(.plain)
        TextField("Round", text: journal.binding).textFieldStyle(.roundedBorder)
        SecureField("Secret", text: journal.binding)
    }, settle: 0.15)
    read(r, "fields", stage)
    look(r, "look", stage)
    let typed = Journal()
    let keyboard = Keyboard()
    defer { keyboard.close() }
    stage.mount(Listed(journal: typed), settle: 0.12)
    keyboard.record(r, "rest")
    typed.set["on"]?()
    stage.settle(0.15)
    r.record("focused.first", responders(stage))
    for (index, text) in ["a", "b"].enumerated() {
        stage.field()?.insertText(text)
        stage.settle(0.1)
        r.record("typed" + String(index) + ".first", responders(stage))
    }
    r.record("typed.state", typed.read["state"]?() ?? "<none>")
    r.record("typed.binding", typed.text)
    r.record("typed.field", stage.field()?.text ?? "<nil>")
    keyboard.record(r, "typed")
}
