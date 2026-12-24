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

@MainActor
func probe_SwiftUI_TextFields_field_system_font(_ r: Recorder) {
    let journal = Journal()
    journal.text = "Hello"
    let stage = Stage()
    defer { stage.close() }
    stage.mount(TextField("Name", text: journal.binding).textFieldStyle(.roundedBorder).frame(width: 220), testFont: false)
    read(r, "fields", stage)
    look(r, "look", stage)
    let large = Journal()
    large.second = "Hello"
    stage.mount(VStack(spacing: 12) {
        TextField("Name", text: large.binding).textFieldStyle(.roundedBorder).measured(large, "empty")
        TextField("Name", text: large.other).textFieldStyle(.roundedBorder).measured(large, "filled")
    }.font(.system(size: 34)).frame(width: 300), testFont: false)
    read(r, "large", stage)
    look(r, "largeLook", stage)
    r.record("largeFrames", large.frames, as: .geometry)
    let tall = Journal()
    tall.text = "a\nb\nc"
    stage.mount(TextField("Notes", text: tall.binding, axis: .vertical).measured(tall, "lines").frame(width: 220), testFont: false)
    read(r, "vertical", stage)
    r.record("verticalFrames", tall.frames, as: .geometry)
    let untyped = Journal()
    stage.mount(TextField("Name", text: untyped.binding).measured(untyped, "plain")
        .font(.system(size: 34)).frame(width: 300), testFont: false)
    read(r, "untyped", stage)
    r.record("untypedFrames", untyped.frames, as: .geometry)
    let prompted = Journal()
    stage.mount(TextField("Name", text: prompted.binding, prompt: Text("Prompt").font(.system(size: 24)))
        .textFieldStyle(.roundedBorder).measured(prompted, "rounded").frame(width: 300), testFont: false)
    read(r, "prompted", stage)
    r.record("promptedFrames", prompted.frames, as: .geometry)
    let hidden = Journal()
    hidden.second = "pw"
    stage.mount(VStack(spacing: 12) {
        SecureField("Password", text: hidden.binding).measured(hidden, "plainEmpty")
        SecureField("Password", text: hidden.other).measured(hidden, "plainFilled")
        SecureField("Password", text: hidden.binding).textFieldStyle(.roundedBorder).measured(hidden, "roundedEmpty")
        SecureField("Password", text: hidden.other).textFieldStyle(.roundedBorder).measured(hidden, "roundedFilled")
    }.frame(width: 300), testFont: false)
    read(r, "secure", stage)
    r.record("secureFrames", hidden.frames, as: .geometry)
}
