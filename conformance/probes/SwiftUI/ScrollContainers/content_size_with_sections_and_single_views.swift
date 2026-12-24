// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import Observation
import ProbeKit

private final class Journal: @unchecked Sendable {
    var frames: [String: CGRect] = [:]
    var built: [String: Int] = [:]
    var alive: Set<String> = []
    var appears: [String: Int] = [:]
    var disappears: [String: Int] = [:]
    var values: [String: Int] = [:]

    func note(_ name: String, _ rect: CGRect) -> Color {
        frames[name] = rect
        return Color.clear
    }
}

@Observable
private final class Model {
    var step = 0
    var extra = 0
    @ObservationIgnored var command: ((ScrollViewProxy) -> Void)?
}

private extension View {
    func mark(_ name: String, _ journal: Journal) -> some View {
        background { GeometryReader { geometry in journal.note(name, geometry.frame(in: .global)) } }
    }
}

private struct Row: View {
    let journal: Journal
    let name: String
    var width: CGFloat? = nil
    var height: CGFloat? = 44
    var color = Color.red

    var body: some View {
        journal.built[name, default: 0] += 1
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

private func ordered(_ names: some Sequence<String>) -> [String] {
    names.sorted { first, second in
        let a = (String(first.prefix { !$0.isNumber }), Int(first.drop { !$0.isNumber }) ?? 0)
        let b = (String(second.prefix { !$0.isNumber }), Int(second.drop { !$0.isNumber }) ?? 0)
        return a < b
    }
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

// Every scroll view of the screen, from top to bottom and then from the leading edge.
@MainActor
private func scrollViews(_ view: UIView) -> [UIScrollView] {
    let found = descendants(view).compactMap { $0 as? UIScrollView }
    let placed = found.enumerated().map { entry in
        (entry.offset, entry.element, entry.element.convert(entry.element.bounds, to: nil))
    }
    return placed.sorted { a, b in
        (a.2.minY.rounded(), a.2.minX.rounded(), a.0) < (b.2.minY.rounded(), b.2.minX.rounded(), b.0)
    }.map { $0.1 }
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.02)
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

// Records the scroll views and the frames of the watched names that are still on screen.
@MainActor
private func capture(_ r: Recorder, _ phase: String, _ journal: Journal, _ view: UIView, watch: [String]) {
    let scrolls = scrollViews(view)
    r.record(phase + "ScrollCount", scrolls.count)
    if !scrolls.isEmpty {
        r.record(phase + "ViewFrames", scrolls.map { numbers($0.convert($0.bounds, to: nil)) }, as: .geometry)
        r.record(phase + "ContentSizes", scrolls.map { [Double($0.contentSize.width), Double($0.contentSize.height)] }, as: .geometry)
        r.record(phase + "Offsets", scrolls.map { [Double($0.contentOffset.x), Double($0.contentOffset.y)] }, as: .geometry)
        r.record(phase + "Insets", scrolls.map { scroll -> [Double] in
            let i = scroll.adjustedContentInset
            return [Double(i.top), Double(i.left), Double(i.bottom), Double(i.right)]
        }, as: .geometry)
    }
    var frames: [String: [Double]] = [:]
    for name in watch {
        if journal.disappears[name] != nil && !journal.alive.contains(name) { continue }
        if let frame = journal.frames[name] { frames[name] = numbers(frame) }
    }
    r.record(phase + "Frames", frames, as: frames.isEmpty ? .value : .geometry)
}

@MainActor
private func captureRows(_ r: Recorder, _ phase: String, _ journal: Journal) {
    r.record(phase + "Built", ordered(journal.built.keys))
    r.record(phase + "Alive", ordered(journal.alive))
}

// Moves the first scroll view to a distance from its resting offset.
@MainActor
private func slide(_ window: UIWindow, _ view: UIView, x: CGFloat = 0, y: CGFloat = 0) {
    guard let scroll = scrollViews(view).first else { return }
    let inset = scroll.adjustedContentInset
    scroll.setContentOffset(CGPoint(x: x - inset.left, y: y - inset.top), animated: false)
    settle(window)
}

// Runs a command with the proxy the reader handed out, from the reader's own onChange.
@MainActor
private func send(_ window: UIWindow, _ model: Model, _ command: @escaping (ScrollViewProxy) -> Void) {
    model.command = command
    model.step += 1
    settle(window)
    model.command = nil
}

private struct Sections: View {
    let journal: Journal
    let count: Int
    let rows: Int
    let header: CGFloat
    let footer: CGFloat
    var body: some View {
        LazyVStack(spacing: 0) {
            ForEach(0..<count, id: \.self) { section in
                Section {
                    ForEach(section * rows..<(section + 1) * rows, id: \.self) { i in Row(journal: journal, name: "r\(i)") }
                } header: {
                    Row(journal: journal, name: "h\(section)", height: header, color: .blue)
                } footer: {
                    Row(journal: journal, name: "f\(section)", height: footer, color: .green)
                }
            }
        }
    }
}

@MainActor
private func sizes<Root: View>(_ r: Recorder, _ key: String, _ journal: Journal, _ root: Root) {
    mounted(root) { window, view in
        capture(r, key + "Rest", journal, view, watch: [])
        r.record(key + "RestBuilt", ordered(journal.built.keys))
        for (index, distance) in [CGFloat(10), 20, 40].enumerated() {
            slide(window, view, y: distance)
            capture(r, key + "Step\(index)", journal, view, watch: [])
            r.record(key + "Step\(index)Built", ordered(journal.built.keys))
        }
    }
}

@MainActor
func probe_SwiftUI_ScrollContainers_content_size_with_sections_and_single_views(_ r: Recorder) {
    let layouts: [(String, Int, Int, CGFloat, CGFloat)] = [
        ("short", 3, 10, 30, 20), ("long", 3, 10, 100, 200), ("single", 1, 30, 30, 20), ("six", 6, 10, 30, 20)
    ]
    for (key, count, rows, header, footer) in layouts {
        let journal = Journal()
        sizes(r, key, journal, ScrollView { Sections(journal: journal, count: count, rows: rows, header: header, footer: footer) })
    }
    for flanked in [true, false] {
        let journal = Journal()
        sizes(r, flanked ? "flanked" : "plain", journal, ScrollView {
            LazyVStack(spacing: 0) {
                if flanked { Row(journal: journal, name: "h0", height: 30, color: .blue) }
                ForEach(0..<40, id: \.self) { i in Row(journal: journal, name: "r\(i)") }
                if flanked { Row(journal: journal, name: "f0", height: 30, color: .green) }
            }
        })
    }
}
