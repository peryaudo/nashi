// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

private struct Item: Equatable, Sendable {
    var name: String
    var count = 1
}

private final class Journal: @unchecked Sendable {
    var events: [String] = []
    var counts: [String: Int] = [:]
    var first: ((Bool) -> Void)?
    var second: ((Bool) -> Void)?
    var item: ((Item?) -> Void)?
    var revise: (() -> Void)?
    var state: () -> [String: String] = { [:] }

    func add(_ name: String) { counts[name, default: 0] += 1 }
}

private struct Controls {
    let journal: Journal
    let first: Binding<Bool>
    let second: Binding<Bool>
    let item: Item?
    let text: Binding<String>
    let other: Binding<String>
    let revision: Int
}

private struct Owner<Content: View>: View {
    let journal: Journal
    let content: @MainActor (Controls) -> Content
    @State private var first: Bool
    @State private var second: Bool
    @State private var item: Item?
    @State private var text: String
    @State private var other = ""
    @State private var revision = 0

    init(journal: Journal, first: Bool, second: Bool, item: Item?, text: String,
         content: @escaping @MainActor (Controls) -> Content) {
        self.journal = journal
        self.content = content
        _first = State(initialValue: first)
        _second = State(initialValue: second)
        _item = State(initialValue: item)
        _text = State(initialValue: text)
    }

    var body: some View {
        journal.add("body")
        journal.first = { first = $0 }
        journal.second = { second = $0 }
        journal.item = { item = $0 }
        journal.revise = { revision += 1 }
        journal.state = { ["first": String(first), "second": String(second), "text": text,
                           "item": item.map { $0.name + String($0.count) } ?? "nil"] }
        let controls = Controls(
            journal: journal,
            first: Binding(get: { first }, set: { value in
                journal.events.append("first=" + String(value))
                first = value
            }),
            second: Binding(get: { second }, set: { value in
                journal.events.append("second=" + String(value))
                second = value
            }),
            item: item,
            text: Binding(get: { text }, set: { value in
                journal.events.append("text=" + value)
                text = value
            }),
            other: Binding(get: { other }, set: { value in
                journal.events.append("other=" + value)
                other = value
            }),
            revision: revision)
        return content(controls)
    }
}

@MainActor
private final class Stage {
    let journal = Journal()
    let window = UIWindow(frame: UIScreen.main.bounds)
    private(set) var host: UIViewController?
    private let original: UIWindow?
    private let animations = UIView.areAnimationsEnabled

    init<Content: View>(first: Bool = false, second: Bool = false, item: Item? = nil, text: String = "",
                        @ViewBuilder content: @escaping @MainActor (Controls) -> Content) {
        let scenes = UIApplication.shared.connectedScenes
        let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
        original = scene?.keyWindow
        window.windowScene = scene
        window.overrideUserInterfaceStyle = .light
        UIView.setAnimationsEnabled(false)
        let root = Owner(journal: journal, first: first, second: second, item: item, text: text, content: content)
            .environment(\.locale, Locale(identifier: "en_US"))
        let controller = UIHostingController(rootView: root)
        host = controller
        window.rootViewController = controller
        window.makeKeyAndVisible()
        settle()
    }

    var top: UIViewController? {
        var found = host
        while let next = found?.presentedViewController { found = next }
        return found
    }

    var presented: Bool { host?.presentedViewController != nil }

    // The view that holds what is on top: the presented controller's, or else the window.
    var surface: UIView {
        if presented, let view = top?.view { return view }
        return window
    }

    func settle(_ seconds: Double = 0.04) {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: seconds)
        window.layoutIfNeeded()
    }

    // Lets a change arrive: until something is presented, or else for a short fixed time.
    func open() {
        _ = ProbeRunLoop.run(until: { self.presented }, timeout: 0.25)
        settle()
    }

    func closed() {
        _ = ProbeRunLoop.run(until: { !self.presented }, timeout: 0.25)
        settle()
    }

    // Longer than any transition, for a presentation that waits for another to leave.
    func rest() {
        ProbeRunLoop.run(for: 0.5)
        settle()
    }

    func close() {
        journal.first?(false)
        journal.second?(false)
        journal.item?(nil)
        closed()
        if presented {
            host?.dismiss(animated: false)
            closed()
        }
        journal.first = nil
        journal.second = nil
        journal.item = nil
        journal.revise = nil
        journal.state = { [:] }
        window.isHidden = true
        window.rootViewController = nil
        host = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
}

// The labels with a text in the view tree. The oracle records no accessibility element of an open
// alert or dialog, and records its texts as UILabels.
@MainActor
private func labelViews(_ view: UIView) -> [UILabel] {
    if view.isHidden || view.alpha < 0.01 { return [] }
    var found: [UILabel] = []
    if let label = view as? UILabel, !(label.text ?? "").isEmpty { found.append(label) }
    for child in view.subviews { found += labelViews(child) }
    return found
}

@MainActor
private func frame(_ view: UIView, _ stage: Stage) -> CGRect {
    view.convert(view.bounds, to: stage.window)
}

// The labels on top, from top to bottom and then from left to right.
@MainActor
private func ordered(_ stage: Stage) -> [UILabel] {
    labelViews(stage.surface).enumerated().sorted { first, second in
        let a = frame(first.element, stage)
        let b = frame(second.element, stage)
        return (a.minY.rounded(), a.minX.rounded(), first.offset) < (b.minY.rounded(), b.minX.rounded(), second.offset)
    }.map { $0.element }
}

// No public call delivers a touch: the accessibility action of the label or of a view that holds it.
@MainActor
private func press(_ label: UILabel, _ stage: Stage) -> Bool {
    let top = stage.surface
    var next: UIView? = label
    while let view = next, view !== top {
        if view.accessibilityActivate() { return true }
        next = view.superview
    }
    return false
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

// The center and the height of a text: its width follows the font, which is the system's here.
private func place(_ rect: CGRect) -> [Double] {
    [Double(rect.midX), Double(rect.midY), Double(rect.height)]
}

// Whether the view is only as wide as a label inside it, so that its width follows the font too.
@MainActor
private func hugs(_ view: UIView) -> Bool {
    view.subviews.contains { child in
        abs(child.bounds.width - view.bounds.width) < 0.5 && (child is UILabel || hugs(child))
    }
}

// The smallest plain view around all of the texts.
@MainActor
private func plate(_ labels: [UILabel], _ stage: Stage) -> [Double] {
    if labels.isEmpty { return [] }
    var best: CGRect?
    var pending = [stage.surface]
    while let view = pending.popLast() {
        if view.isHidden || view.alpha < 0.01 { continue }
        pending += view.subviews
        guard type(of: view) == UIView.self, !hugs(view) else { continue }
        let rect = frame(view, stage)
        let holds = labels.allSatisfy { label in
            let inner = frame(label, stage)
            return rect.contains(CGPoint(x: inner.midX, y: inner.midY))
        }
        if holds, rect.width * rect.height < (best.map { $0.width * $0.height } ?? .infinity) { best = rect }
    }
    return best.map { numbers($0) } ?? []
}

// The writes and calls since the last reading, the state, and what is on top.
@MainActor
private func observe(_ r: Recorder, _ key: String, _ stage: Stage, frames: Bool = false) {
    r.record(key + ".events", stage.journal.events)
    stage.journal.events = []
    r.record(key + ".state", stage.journal.state())
    r.record(key + ".presented", stage.presented)
    let found = ordered(stage)
    r.record(key + ".texts", found.map { $0.text ?? "" })
    if frames {
        let places = found.map { place(frame($0, stage)) }
        r.record(key + ".places", places, as: places.isEmpty ? .value : .geometry)
        let around = plate(found, stage)
        r.record(key + ".plate", around, as: around.isEmpty ? .value : .geometry)
    }
}

@MainActor
private func activate(_ r: Recorder, _ key: String, _ title: String, _ stage: Stage) {
    let found = ordered(stage).filter { $0.text == title }
    r.record(key + ".matches", found.count)
    r.record(key + ".returned", found.first.map { press($0, stage) })
    stage.closed()
}

// Mounts the content, turns the first binding on, reads, and closes.
@MainActor
private func opened<Content: View>(_ r: Recorder, _ key: String, frames: Bool = false,
                                   @ViewBuilder content: @escaping @MainActor (Controls) -> Content) {
    let stage = Stage(content: content)
    defer { stage.close() }
    stage.journal.first?(true)
    stage.open()
    observe(r, key, stage, frames: frames)
}

@MainActor
private func fields(_ root: UIView) -> [UITextField] {
    var found: [UITextField] = []
    var pending = [root]
    while let view = pending.popLast() {
        if let field = view as? UITextField {
            found.append(field)
        } else {
            pending.append(contentsOf: view.subviews.reversed())
        }
    }
    return found.sorted { first, second in
        let a = first.convert(first.bounds, to: nil)
        let b = second.convert(second.bounds, to: nil)
        return (a.minY, a.minX) < (b.minY, b.minX)
    }
}

@MainActor
private func readFields(_ r: Recorder, _ key: String, _ stage: Stage, frames: Bool = false) {
    let found = fields(stage.window)
    r.record(key + ".count", found.count)
    r.record(key + ".text", found.map { $0.text ?? "<nil>" })
    r.record(key + ".placeholder", found.map { $0.placeholder ?? "<nil>" })
    r.record(key + ".secure", found.map { $0.isSecureTextEntry })
    r.record(key + ".first", found.map { $0.isFirstResponder })
    if frames {
        let rects = found.map { numbers($0.convert($0.bounds, to: stage.window)) }
        r.record(key + ".frames", rects, as: rects.isEmpty ? .value : .geometry)
    }
}

// The traits by name: the case each one equals.
@MainActor
private func keyboardName(_ field: UITextField) -> String {
    let all: [(UIKeyboardType, String)] = [(.default, "default"), (.asciiCapable, "asciiCapable"),
        (.numbersAndPunctuation, "numbersAndPunctuation"), (.URL, "URL"), (.numberPad, "numberPad"),
        (.phonePad, "phonePad"), (.namePhonePad, "namePhonePad"), (.emailAddress, "emailAddress"),
        (.decimalPad, "decimalPad"), (.twitter, "twitter"), (.webSearch, "webSearch"),
        (.asciiCapableNumberPad, "asciiCapableNumberPad")]
    return all.first { $0.0 == field.keyboardType }?.1 ?? "other"
}

@MainActor
private func returnName(_ field: UITextField) -> String {
    let all: [(UIReturnKeyType, String)] = [(.default, "default"), (.go, "go"), (.google, "google"),
        (.join, "join"), (.next, "next"), (.route, "route"), (.search, "search"), (.send, "send"),
        (.yahoo, "yahoo"), (.done, "done"), (.emergencyCall, "emergencyCall"), (.continue, "continue")]
    return all.first { $0.0 == field.returnKeyType }?.1 ?? "other"
}

@MainActor
private func capitalizationName(_ field: UITextField) -> String {
    let all: [(UITextAutocapitalizationType, String)] = [(.none, "none"), (.words, "words"),
        (.sentences, "sentences"), (.allCharacters, "allCharacters")]
    return all.first { $0.0 == field.autocapitalizationType }?.1 ?? "other"
}

@MainActor
func probe_SwiftUI_Dialogs_field_keyboard_traits_and_submit(_ r: Recorder) {
    do {
        let stage = Stage { c in
            Text("Base").alert("Submit", isPresented: c.first) {
                TextField("Entry", text: c.text)
                    .keyboardType(.emailAddress)
                    .submitLabel(.send)
                    .textInputAutocapitalization(.never)
                    .onSubmit { c.journal.events.append("inner submit") }
                Button("Done") { c.journal.events.append("button") }
            }
            .onSubmit { c.journal.events.append("outer submit") }
        }
        defer { stage.close() }
        stage.journal.first?(true)
        stage.open()
        if let field = fields(stage.window).first {
            r.record("email.traits", [keyboardName(field), returnName(field), capitalizationName(field)])
            r.record("email.became", field.becomeFirstResponder())
            field.insertText("Ab")
            stage.settle()
            stage.journal.events = []
            r.record("email.returned", field.delegate?.textFieldShouldReturn?(field))
            stage.settle(0.2)
        }
        observe(r, "email.after", stage)
    }
    do {
        let stage = Stage { c in
            Text("Base").alert("Submit", isPresented: c.first) {
                TextField("Entry", text: c.text)
                    .keyboardType(.numberPad)
                    .submitLabel(.search)
                    .textInputAutocapitalization(.characters)
                    .onSubmit { c.journal.events.append("inner submit") }
                Button("Done") { c.journal.events.append("button") }
            }
            .onSubmit { c.journal.events.append("outer submit") }
        }
        defer { stage.close() }
        stage.journal.first?(true)
        stage.open()
        if let field = fields(stage.window).first {
            r.record("number.traits", [keyboardName(field), returnName(field), capitalizationName(field)])
            r.record("number.became", field.becomeFirstResponder())
            field.insertText("Ab")
            stage.settle()
            stage.journal.events = []
            r.record("number.returned", field.delegate?.textFieldShouldReturn?(field))
            stage.settle(0.2)
        }
        observe(r, "number.after", stage)
    }
}
