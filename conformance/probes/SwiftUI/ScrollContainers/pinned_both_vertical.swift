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
    ProbeRunLoop.run(for: 0.05)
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
    let horizontal: Bool
    var body: some View {
        ForEach(0..<3, id: \.self) { section in
            Section {
                ForEach(section * 100..<section * 100 + 10, id: \.self) { i in
                    Row(journal: journal, name: "r\(i)", width: horizontal ? 44 : nil, height: horizontal ? 80 : 44)
                }
            } header: {
                Row(journal: journal, name: "h\(section)", width: horizontal ? 30 : nil, height: horizontal ? 80 : 30, color: .blue)
            } footer: {
                Row(journal: journal, name: "f\(section)", width: horizontal ? 20 : nil, height: horizontal ? 80 : 20, color: .green)
            }
        }
    }
}

private struct SpacedSections: View {
    let journal: Journal
    var body: some View {
        ForEach(0..<5, id: \.self) { section in
            Section {
                ForEach(section * 100..<section * 100 + 5, id: \.self) { i in Row(journal: journal, name: "r\(i)") }
            } header: {
                Row(journal: journal, name: "h\(section)", height: 36, color: .blue)
            } footer: {
                Row(journal: journal, name: "f\(section)", height: 24, color: .green)
            }
        }
    }
}

@MainActor
func probe_SwiftUI_ScrollContainers_pinned_both_vertical(_ r: Recorder) {
    let journal = Journal()
    mounted(ScrollView(.vertical) {
        LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders, .sectionFooters]) { Sections(journal: journal, horizontal: false) }
    }) { window, view in
        capture(r, "rest", journal, view, watch: ["h0", "h1", "h2", "f0", "f1", "f2", "r0", "r100"])
        slide(window, view, y: 100)
        capture(r, "step0", journal, view, watch: ["h0", "h1", "h2", "f0", "f1", "f2", "r0", "r100"])
        slide(window, view, y: 480)
        capture(r, "step1", journal, view, watch: ["h0", "h1", "h2", "f0", "f1", "f2", "r0", "r100"])
        slide(window, view, y: 700)
        capture(r, "step2", journal, view, watch: ["h0", "h1", "h2", "f0", "f1", "f2", "r0", "r100"])
    }
    // The same pushes where the stack's spacing is not zero, given or left to the default: at these offsets a
    // header at the top and a footer at the bottom are each being pushed by another part of their section.
    for (key, spacing) in [("spaced", CGFloat(10)), ("unset", nil)] as [(String, CGFloat?)] {
        let spaced = Journal()
        mounted(ScrollView(.vertical) {
            LazyVStack(spacing: spacing, pinnedViews: [.sectionHeaders, .sectionFooters]) { SpacedSections(journal: spaced) }
        }) { window, view in
            let watch = ["h0", "h1", "h2", "h3", "f0", "f1", "f2", "f3", "r0", "r4", "r100", "r300"]
            for offset in [CGFloat(285), 310, 330] {
                slide(window, view, y: offset)
                let name = "\(key)\(Int(offset))"
                let at = scrollViews(view).map { Double($0.contentOffset.y) }
                r.record(name + "Offsets", at, as: at.isEmpty ? .value : .geometry)
                var frames: [String: [Double]] = [:]
                for part in watch where spaced.alive.contains(part) {
                    if let frame = spaced.frames[part] { frames[part] = numbers(frame) }
                }
                r.record(name + "Frames", frames, as: frames.isEmpty ? .value : .geometry)
            }
        }
    }
}
