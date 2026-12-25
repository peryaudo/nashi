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
func probe_SwiftUI_LazyGrids_item_alignment(_ r: Recorder) {
    let pairs: [(String, Alignment?, Alignment?)] = [
        ("corners", .topLeading, .bottomTrailing), ("otherCorners", .topTrailing, .bottomLeading),
        ("edges", .top, .leading), ("otherEdges", .bottom, .trailing), ("unset", nil, .center)
    ]
    for (key, first, second) in pairs {
        layout(r, key + "Columns") { j in
            ScrollView {
                LazyVGrid(columns: [GridItem(.fixed(90), alignment: first), GridItem(.fixed(90), alignment: second),
                                    GridItem(.fixed(90))]) {
                    Cell(j, "c0", width: 30, height: 20)
                    Cell(j, "c1", width: 50, height: 24)
                    Cell(j, "c2", width: 60, height: 70)
                }
            }
            .frame(width: 320, height: 300)
        }
        layout(r, key + "Rows") { j in
            ScrollView(.horizontal) {
                LazyHGrid(rows: [GridItem(.fixed(90), alignment: first), GridItem(.fixed(90), alignment: second),
                                 GridItem(.fixed(90))]) {
                    Cell(j, "c0", width: 30, height: 20)
                    Cell(j, "c1", width: 50, height: 24)
                    Cell(j, "c2", width: 70, height: 60)
                }
            }
            .frame(width: 340, height: 300)
        }
    }
}
