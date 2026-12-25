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

@MainActor
private func elements(_ view: UIView, _ depth: Int = 0) -> [UIView] {
    if view.isHidden || view.alpha < 0.01 || depth > 60 { return [] }
    if view.isAccessibilityElement { return [view] }
    if let listed = view.accessibilityElements, !listed.isEmpty {
        return listed.flatMap { element in (element as? UIView).map { elements($0, depth + 1) } ?? [] }
    }
    let count = view.accessibilityElementCount()
    if count != NSNotFound, count > 0 {
        return (0..<min(count, 100)).flatMap { index in
            (view.accessibilityElement(at: index) as? UIView).map { elements($0, depth + 1) } ?? []
        }
    }
    return view.subviews.flatMap { elements($0, depth + 1) }
}

// The elements from top to bottom and then from left to right.
@MainActor
private func ordered(_ view: UIView) -> [UIView] {
    elements(view).enumerated().sorted { first, second in
        let a = first.element.accessibilityFrame
        let b = second.element.accessibilityFrame
        return (a.minY.rounded(), a.minX.rounded(), first.offset) < (b.minY.rounded(), b.minX.rounded(), second.offset)
    }.map { $0.element }
}

private func traitNames(_ traits: UIAccessibilityTraits) -> [String] {
    let known: [(UIAccessibilityTraits, String)] = [(.button, "button"), (.selected, "selected"),
        (.image, "image"), (.staticText, "staticText"), (.header, "header"), (.notEnabled, "notEnabled")]
    return known.filter { traits.contains($0.0) }.map { $0.1 }
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

// The writes and calls since the last reading, the state, and what is on top.
@MainActor
private func observe(_ r: Recorder, _ key: String, _ stage: Stage, frames: Bool = false) {
    r.record(key + ".events", stage.journal.events)
    stage.journal.events = []
    r.record(key + ".state", stage.journal.state())
    r.record(key + ".presented", stage.presented)
    let found = ordered(stage.surface)
    r.record(key + ".labels", found.map { $0.accessibilityLabel ?? "" })
    r.record(key + ".traits", found.map { traitNames($0.accessibilityTraits) })
    if frames {
        let rects = found.map { numbers($0.accessibilityFrame) }
        r.record(key + ".frames", rects, as: rects.isEmpty ? .value : .geometry)
    }
}

// The public accessibility action of the element with this label: no public call delivers a touch.
@MainActor
private func activate(_ r: Recorder, _ key: String, _ label: String, _ stage: Stage) {
    let found = ordered(stage.surface).filter { $0.accessibilityLabel == label }
    r.record(key + ".matches", found.count)
    r.record(key + ".returned", found.first?.accessibilityActivate())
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
func probe_SwiftUI_Dialogs_activate_again(_ r: Recorder) {
    do {
        let stage = Stage() { c in
            Text("Base").alert("Again", isPresented: c.first) {
            Button("Upload") { c.journal.events.append("Upload first=" + String(c.first.wrappedValue)) }
            Button("Skip", role: .cancel) { c.journal.events.append("Skip first=" + String(c.first.wrappedValue)) }
            Button("Drop", role: .destructive) { c.journal.events.append("Drop first=" + String(c.first.wrappedValue)) }
        }
        }
        defer { stage.close() }
        stage.journal.first?(true)
        stage.open()
        stage.journal.events = []
        do {
            let found = ordered(stage.surface).filter { $0.accessibilityLabel == "Drop" }
            r.record("a.Drop.matches", found.count)
            r.record("a.Drop.returned", found.first?.accessibilityActivate())
            r.record("a.Drop.atOnce", stage.journal.events)
            r.record("a.Drop.presentedAtOnce", stage.presented)
            stage.closed()
            observe(r, "a.Drop", stage)
            stage.journal.first?(false)
            stage.closed()
            stage.journal.events = []
        }
        stage.journal.first?(true)
        stage.open()
        stage.journal.events = []
        do {
            let found = ordered(stage.surface).filter { $0.accessibilityLabel == "Skip" }
            r.record("a.Skip.matches", found.count)
            r.record("a.Skip.returned", found.first?.accessibilityActivate())
            r.record("a.Skip.atOnce", stage.journal.events)
            r.record("a.Skip.presentedAtOnce", stage.presented)
            stage.closed()
            observe(r, "a.Skip", stage)
            stage.journal.first?(false)
            stage.closed()
            stage.journal.events = []
        }
    }
    do {
        let stage = Stage() { c in
            Text("Base").confirmationDialog("Again", isPresented: c.first) {
            Button("Pin") { c.journal.events.append("Pin first=" + String(c.first.wrappedValue)) }
            Button("Hide", role: .destructive) { c.journal.events.append("Hide first=" + String(c.first.wrappedValue)) }
        }
        }
        defer { stage.close() }
        stage.journal.first?(true)
        stage.open()
        stage.journal.events = []
        do {
            let found = ordered(stage.surface).filter { $0.accessibilityLabel == "Hide" }
            r.record("b.Hide.matches", found.count)
            r.record("b.Hide.returned", found.first?.accessibilityActivate())
            r.record("b.Hide.atOnce", stage.journal.events)
            r.record("b.Hide.presentedAtOnce", stage.presented)
            stage.closed()
            observe(r, "b.Hide", stage)
            stage.journal.first?(false)
            stage.closed()
            stage.journal.events = []
        }
        stage.journal.first?(true)
        stage.open()
        stage.journal.events = []
        do {
            let found = ordered(stage.surface).filter { $0.accessibilityLabel == "Pin" }
            r.record("b.Pin.matches", found.count)
            r.record("b.Pin.returned", found.first?.accessibilityActivate())
            r.record("b.Pin.atOnce", stage.journal.events)
            r.record("b.Pin.presentedAtOnce", stage.presented)
            stage.closed()
            observe(r, "b.Pin", stage)
            stage.journal.first?(false)
            stage.closed()
            stage.journal.events = []
        }
    }
}
