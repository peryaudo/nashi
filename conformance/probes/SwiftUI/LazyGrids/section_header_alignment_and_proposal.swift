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

private struct Sections: View {
    let journal: Journal
    var horizontal = false
    var sections = 2
    var rows = 3
    var headerWidth: CGFloat? = nil
    var headerLength: CGFloat = 24
    var footerLength: CGFloat = 16

    var body: some View {
        ForEach(0..<sections, id: \.self) { section in
            Section {
                ForEach(section * 100..<section * 100 + rows, id: \.self) { i in
                    Cell(journal, "r\(i)", width: horizontal ? 40 : nil, height: horizontal ? nil : 40)
                }
            } header: {
                Cell(journal, "h\(section)", width: horizontal ? headerLength : headerWidth,
                     height: horizontal ? headerWidth : headerLength, color: .blue)
            } footer: {
                Cell(journal, "f\(section)", width: horizontal ? footerLength : headerWidth,
                     height: horizontal ? headerWidth : footerLength, color: .green)
            }
        }
    }
}

@MainActor
func probe_SwiftUI_LazyGrids_section_header_alignment_and_proposal(_ r: Recorder) {
    for (key, alignment) in [("leading", HorizontalAlignment.leading), ("center", .center), ("trailing", .trailing)] {
        layout(r, key + "Narrow") { j in
            ScrollView {
                LazyVGrid(columns: [GridItem(.fixed(70)), GridItem(.fixed(90))], alignment: alignment) {
                    Sections(journal: j, sections: 1, headerWidth: 50)
                }
            }
            .frame(width: 320, height: 500)
        }
    }
    for (key, alignment) in [("top", VerticalAlignment.top), ("bottom", .bottom)] {
        layout(r, key + "Narrow") { j in
            ScrollView(.horizontal) {
                LazyHGrid(rows: [GridItem(.fixed(70)), GridItem(.fixed(90))], alignment: alignment) {
                    Sections(journal: j, horizontal: true, sections: 1, headerWidth: 50)
                }
            }
            .frame(width: 340, height: 300)
        }
    }
    layout(r, "reader") { j in
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible(maximum: 60)), GridItem(.flexible(maximum: 60))]) {
                Section {
                    Cell(j, "c0")
                } header: {
                    GeometryReader { _ in Color.blue }.mark("header", j)
                } footer: {
                    Color.green.mark("footer", j)
                }
            }
        }
        .frame(width: 320, height: 500)
    }
}
