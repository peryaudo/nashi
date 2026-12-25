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

private struct VGridBox: View {
    let journal: Journal
    let columns: [GridItem]
    var count = 7
    var width: CGFloat = 300
    var alignment = HorizontalAlignment.center
    var spacing: CGFloat? = 6
    var cellWidth: CGFloat? = nil

    var body: some View {
        ScrollView(.vertical) {
            LazyVGrid(columns: columns, alignment: alignment, spacing: spacing) {
                ForEach(0..<count, id: \.self) { i in Cell(journal, "c\(i)", width: cellWidth, height: 30) }
            }
            .mark("grid", journal)
        }
        .frame(width: width, height: 500)
        .mark("view", journal)
    }
}

private struct HGridBox: View {
    let journal: Journal
    let rows: [GridItem]
    var count = 7
    var height: CGFloat = 300
    var alignment = VerticalAlignment.center
    var spacing: CGFloat? = 6
    var cellHeight: CGFloat? = nil

    var body: some View {
        ScrollView(.horizontal) {
            LazyHGrid(rows: rows, alignment: alignment, spacing: spacing) {
                ForEach(0..<count, id: \.self) { i in Cell(journal, "c\(i)", width: 30, height: cellHeight) }
            }
            .mark("grid", journal)
        }
        .frame(width: 340, height: height)
        .mark("view", journal)
    }
}

@MainActor
func probe_SwiftUI_LazyGrids_rounding_of_shares(_ r: Recorder) {
    layout(r, "thirds") { j in VGridBox(journal: j, columns: [GridItem(.flexible(), spacing: 0), GridItem(.flexible(), spacing: 0), GridItem(.flexible())], width: 100) }
    layout(r, "thirdsSpaced") { j in VGridBox(journal: j, columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible())], width: 200) }
    layout(r, "sevenths") { j in VGridBox(journal: j, columns: [GridItem(.flexible(minimum: 1), spacing: 1), GridItem(.flexible(minimum: 1), spacing: 1), GridItem(.flexible(minimum: 1), spacing: 1), GridItem(.flexible(minimum: 1), spacing: 1), GridItem(.flexible(minimum: 1), spacing: 1), GridItem(.flexible(minimum: 1), spacing: 1), GridItem(.flexible(minimum: 1), spacing: 1)], count: 14, width: 300) }
    layout(r, "adaptive") { j in VGridBox(journal: j, columns: [GridItem(.adaptive(minimum: 30), spacing: 0)], count: 14, width: 200) }
    layout(r, "fraction") { j in VGridBox(journal: j, columns: [GridItem(.fixed(33.3), spacing: 0.4), GridItem(.fixed(33.3), spacing: 0.4), GridItem(.fixed(33.3))], width: 300) }
    layout(r, "rows") { j in HGridBox(journal: j, rows: [GridItem(.flexible(), spacing: 0), GridItem(.flexible(), spacing: 0), GridItem(.flexible())], height: 200) }
}
