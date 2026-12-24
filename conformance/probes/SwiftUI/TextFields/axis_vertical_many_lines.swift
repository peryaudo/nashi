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

private extension View {
    func measured(_ journal: Journal, _ name: String) -> some View {
        background {
            GeometryReader { proxy in
                let _ = journal.frames[name] = coordinates(proxy.frame(in: .global))
                Color.clear
            }
        }
    }
}

// What surrounds and fills each vertical field: views outside it that have a border, a corner radius or a
// background, the field's own, its scroll offset and an empty one's placeholder label.
@MainActor
private func surroundings(_ r: Recorder, _ key: String, _ stage: Stage) {
    var decorated: [[Double]] = []
    var pending: [UIView] = stage.host?.view.subviews ?? []
    while let view = pending.popLast() {
        if view is UITextView { continue }
        if view.layer.borderWidth > 0 || view.layer.cornerRadius > 0 || (view.backgroundColor?.cgColor.alpha ?? 0) > 0 {
            decorated.append(coordinates(view.convert(view.bounds, to: stage.window))
                + [Double(view.layer.borderWidth), Double(view.layer.cornerRadius)])
        }
        pending.append(contentsOf: view.subviews.reversed())
    }
    r.record(key + ".decorated", decorated, as: decorated.isEmpty ? .value : .geometry)
    let areas = stage.fields.compactMap { $0 as? UITextView }
    r.record(key + ".borders", areas.map { [Double($0.layer.borderWidth), Double($0.layer.cornerRadius)] }, as: .geometry)
    r.record(key + ".contentOffsets", areas.map { [Double($0.contentOffset.x), Double($0.contentOffset.y)] }, as: .geometry)
    let labels = areas.filter { ($0.text ?? "").isEmpty }.flatMap { area in
        area.subviews.compactMap { $0 as? UILabel }.filter { !$0.isHidden }.map { coordinates($0.convert($0.bounds, to: area)) }
    }
    r.record(key + ".placeholderLabels", labels, as: labels.isEmpty ? .value : .geometry)
}

@MainActor
func probe_SwiftUI_TextFields_axis_vertical_many_lines(_ r: Recorder) {
    let journal = Journal()
    journal.text = "First\nSecond\nThird"
    journal.second = String(repeating: "word ", count: 60)
    let stage = Stage()
    defer { stage.close() }
    stage.mount(VStack(spacing: 10) {
        TextField("Lines", text: journal.binding, axis: .vertical).measured(journal, "lines")
        TextField("Wrapped", text: journal.other, axis: .vertical).frame(height: 60).measured(journal, "overflow")
    }.frame(width: 200))
    read(r, "fields", stage)
    r.record("frames", journal.frames, as: .geometry)
    for (key, testFont) in [("face", true), ("system", false)] {
        let rounded = Journal()
        rounded.second = "One"
        let three = Journal()
        three.text = "a\nb\nc"
        stage.mount(VStack(spacing: 8) {
            TextField("Empty", text: rounded.binding, axis: .vertical).measured(rounded, "empty")
            TextField("Single", text: rounded.other, axis: .vertical).measured(rounded, "single")
            TextField("Several", text: three.binding, axis: .vertical).measured(rounded, "several")
            TextField("Empty", text: rounded.binding, axis: .vertical).frame(height: 70).measured(rounded, "emptyFixed")
            TextField("Single", text: rounded.other, axis: .vertical).frame(height: 70).measured(rounded, "singleFixed")
            TextField("Several", text: three.binding, axis: .vertical).frame(height: 40).measured(rounded, "severalFixed")
        }.textFieldStyle(.roundedBorder).frame(width: 220), testFont: testFont)
        read(r, key, stage)
        surroundings(r, key, stage)
        r.record(key + ".layout", rounded.frames, as: .geometry)
    }
}
