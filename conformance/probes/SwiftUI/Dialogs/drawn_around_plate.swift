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

/// The window drawn at one pixel per point, as sRGB bytes.
private struct Drawing {
    let width: Int
    let height: Int
    let rowBytes: Int
    let bytes: [UInt8]

    @MainActor
    init?(_ window: UIWindow) {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        format.preferredRange = .standard
        let size = window.bounds.size
        let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        let width = Int(size.width)
        let height = Int(size.height)
        guard let cg = image.cgImage,
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = context.data else { return nil }
        context.setBlendMode(.copy)
        context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
        let rowBytes = context.bytesPerRow
        let start = data.assumingMemoryBound(to: UInt8.self)
        bytes = Array(UnsafeBufferPointer(start: start, count: rowBytes * height))
        self.width = width
        self.height = height
        self.rowBytes = rowBytes
        withExtendedLifetime(context) {}
    }

    func color(_ x: Int, _ y: Int) -> [Double] {
        let offset = min(y, height - 1) * rowBytes + min(x, width - 1) * 4
        return (0..<4).map { (Double(bytes[offset + $0]) / 255 * 1_000_000).rounded() / 1_000_000 }
    }
}

@MainActor
func probe_SwiftUI_Dialogs_drawn_around_plate(_ r: Recorder) {
    for key in ["alert", "dialog"] {
        let stage = Stage { c in
            let base = Color(UIColor(white: 1, alpha: 1)).ignoresSafeArea()
            return Group {
                if key == "alert" {
                    base.alert("Look", isPresented: c.first) { Button("OK") {} } message: { Text("Plate") }
                } else {
                    base.confirmationDialog("Look", isPresented: c.first, titleVisibility: .visible) { Button("OK") {} } message: { Text("Plate") }
                }
            }
        }
        defer { stage.close() }
        let points: [(Int, Int)] = stride(from: 100, through: 860, by: 8).map { (120, $0) } + stride(from: 2, through: 100, by: 4).map { ($0, 437) }
        for phase in ["before", "open"] {
            if phase == "open" {
                stage.journal.first?(true)
                stage.open()
            }
            r.record(key + "." + phase + ".presented", stage.presented)
            if let drawing = Drawing(stage.window) {
                r.record(key + "." + phase + ".rgba", points.map { drawing.color($0.0, $0.1) }, as: .sample)
            } else {
                r.record(key + "." + phase + ".drawn", false)
            }
        }
    }
}
