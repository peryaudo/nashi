// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var frames: [String: CGRect] = [:]
    var sizes: [String: [Double]] = [:]
    var built: [String: Int] = [:]
    var bodies: [String: Int] = [:]
    var alive: Set<String> = []
    var appears: [String: Int] = [:]
    var disappears: [String: Int] = [:]

    func note(_ name: String, _ rect: CGRect) -> Color {
        frames[name] = rect
        return Color.clear
    }
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

private extension View {
    func mark(_ name: String, _ journal: Journal) -> some View {
        background { GeometryReader { geometry in journal.note(name, geometry.frame(in: .global)) } }
    }
}

private struct Cell: View {
    let journal: Journal
    let name: String
    var width: CGFloat? = nil
    var height: CGFloat? = 30
    var color = Color.red

    init(_ journal: Journal, _ name: String, width: CGFloat? = nil, height: CGFloat? = 30, color: Color = .red) {
        self.journal = journal
        self.name = name
        self.width = width
        self.height = height
        self.color = color
        journal.built[name, default: 0] += 1
    }

    var body: some View {
        journal.bodies[name, default: 0] += 1
        return color.frame(width: width, height: height)
            .mark(name, journal)
            .onAppear {
                journal.alive.insert(name)
                journal.appears[name, default: 0] += 1
            }
            .onDisappear {
                journal.alive.remove(name)
                journal.disappears[name, default: 0] += 1
            }
    }
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.03)
    window.layoutIfNeeded()
}

// Shows the root in a window of its own, without animations, and restores the previous key window.
@MainActor
private func mounted<Root: View>(_ root: Root, _ use: (UIWindow, UIView) -> Void) {
    let host = UIHostingController(rootView: root)
    let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle(window)
    use(window, host.view)
}

// Records the frames of the marked views that are mounted, or that never appear by their nature.
@MainActor
private func frames(_ r: Recorder, _ key: String, _ journal: Journal) {
    var result: [String: [Double]] = [:]
    for (name, frame) in journal.frames {
        if journal.disappears[name] != nil && !journal.alive.contains(name) { continue }
        result[name] = numbers(frame)
    }
    r.record(key, result, as: result.isEmpty ? .value : .geometry)
}

// Lays the root out at the top leading corner and records every marked frame.
@MainActor
private func layout<Root: View>(_ r: Recorder, _ key: String, _ make: (Journal) -> Root) {
    let journal = Journal()
    mounted(make(journal).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)) { _, _ in
        frames(r, key, journal)
    }
}

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

@MainActor
private func scrollView(_ view: UIView) -> UIScrollView? {
    descendants(view).compactMap { $0 as? UIScrollView }.first
}

// Records the content size and offset of the first scroll view.
@MainActor
private func metrics(_ r: Recorder, _ key: String, _ view: UIView) {
    guard let scroll = scrollView(view) else {
        r.record(key + "Missing", true)
        return
    }
    r.record(key + "Content", [Double(scroll.contentSize.width), Double(scroll.contentSize.height)], as: .geometry)
    r.record(key + "Offset", [Double(scroll.contentOffset.x), Double(scroll.contentOffset.y)], as: .geometry)
}

// Moves the first scroll view to a distance from its resting offset.
@MainActor
private func slide(_ window: UIWindow, _ view: UIView, x: CGFloat = 0, y: CGFloat = 0) {
    guard let scroll = scrollView(view) else { return }
    let inset = scroll.adjustedContentInset
    scroll.setContentOffset(CGPoint(x: x - inset.left, y: y - inset.top), animated: false)
    settle(window)
}

private func ordered(_ names: some Sequence<String>) -> [String] {
    names.sorted { first, second in
        let a = (String(first.prefix { !$0.isNumber }), Int(first.drop { !$0.isNumber }) ?? 0)
        let b = (String(second.prefix { !$0.isNumber }), Int(second.drop { !$0.isNumber }) ?? 0)
        return a < b
    }
}

// Which marked views are mounted, and how often each appeared and disappeared.
@MainActor
private func mounting(_ r: Recorder, _ key: String, _ journal: Journal) {
    r.record(key + "Alive", ordered(journal.alive))
    r.record(key + "Built", ordered(journal.built.keys))
    r.record(key + "Appears", journal.appears)
    r.record(key + "Disappears", journal.disappears)
}

import Observation
@Observable
private final class Model {
    var breadth: CGFloat = 0
}

private struct Sizes {
    let sections: Int
    let cells: Int
    let row: CGFloat
    let header: CGFloat
    let footer: CGFloat
}

private struct ResizedSections: View {
    let journal: Journal
    let model: Model
    let horizontal: Bool
    let sizes: Sizes

    var body: some View {
        let items = [GridItem(.adaptive(minimum: 60), spacing: 5)]
        let content = ForEach(0..<sizes.sections, id: \.self) { section in
            Section {
                ForEach(section * 100..<section * 100 + sizes.cells, id: \.self) { i in
                    Cell(journal, "r\(i)", width: horizontal ? sizes.row : nil, height: horizontal ? nil : sizes.row)
                }
            } header: {
                Cell(journal, "h\(section)", width: horizontal ? sizes.header : nil,
                     height: horizontal ? nil : sizes.header, color: .blue)
            } footer: {
                Cell(journal, "f\(section)", width: horizontal ? sizes.footer : nil,
                     height: horizontal ? nil : sizes.footer, color: .green)
            }
        }
        return ScrollView(horizontal ? .horizontal : .vertical) {
            if horizontal {
                LazyHGrid(rows: items, spacing: 5) { content }
            } else {
                LazyVGrid(columns: items, spacing: 5) { content }
            }
        }
        .frame(width: horizontal ? 300 : model.breadth, height: horizontal ? model.breadth : 300)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

// Changes the breadth of an unscrolled grid twice.
@MainActor
private func resized(_ r: Recorder, _ key: String, _ horizontal: Bool, _ sizes: Sizes, _ breadths: [CGFloat]) {
    let journal = Journal()
    let model = Model()
    model.breadth = breadths[0]
    mounted(ResizedSections(journal: journal, model: model, horizontal: horizontal, sizes: sizes)) { window, view in
        for (step, breadth) in breadths.enumerated() {
            model.breadth = breadth
            settle(window)
            let name = key + "Step\(step)"
            metrics(r, name, view)
            var result: [String: [Double]] = [:]
            for (part, frame) in journal.frames where journal.alive.contains(part) {
                result[part] = numbers(frame)
            }
            r.record(name + "Frames", result, as: result.isEmpty ? .value : .geometry)
            r.record(name + "Built", ordered(journal.built.keys))
        }
    }
}

@MainActor
func probe_SwiftUI_LazyGrids_sectioned_content_size_after_columns_width_change(_ r: Recorder) {
    let long = Sizes(sections: 3, cells: 24, row: 40, header: 24, footer: 16)
    let short = Sizes(sections: 2, cells: 7, row: 30, header: 55, footer: 9)
    resized(r, "longShrink", false, long, [300, 190, 340])
    resized(r, "shortGrow", false, short, [180, 330, 250])
}
