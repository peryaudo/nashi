// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import CoreText
import ProbeKit

private final class Journal: @unchecked Sendable {
    var frames: [String: CGRect] = [:]
    var alive: Set<String> = []
    var appears: Set<String> = []

    func note(_ name: String, _ rect: CGRect) -> Color {
        frames[name] = rect
        return Color.clear
    }

    // The frames of the views of one kind that have appeared, have not left and reach into the screen.
    func onScreen(_ prefix: String, _ screen: CGRect) -> [String: [Double]] {
        var found: [String: [Double]] = [:]
        for (name, rect) in frames where name.hasPrefix(prefix) {
            if appears.contains(name) && !alive.contains(name) { continue }
            if rect.maxY <= screen.minY + 0.5 || rect.minY >= screen.maxY - 0.5 { continue }
            found[name] = [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
        }
        return found
    }
}

private extension View {
    func mark(_ name: String, _ journal: Journal) -> some View {
        background { GeometryReader { geometry in journal.note(name, geometry.frame(in: .global)) } }
            .onAppear {
                journal.alive.insert(name)
                journal.appears.insert(name)
            }
            .onDisappear { journal.alive.remove(name) }
    }
}

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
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
    settle(window)
    use(window, host.view)
}

@MainActor
private func withTestFace(_ r: Recorder, _ observe: () -> Void) {
    let file = "LiberationSans-Regular"
    let manager = FileManager.default
    var url = Bundle.main.url(forResource: file, withExtension: "ttf")
    if url == nil {
        var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + file + ".ttf")
            if manager.fileExists(atPath: candidate.path) { url = candidate; break }
            let parent = directory.deletingLastPathComponent()
            if parent == directory { break }
            directory = parent
        }
    }
    guard let url else { r.record("testFontAvailable", false); return }
    let registered = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    defer {
        #if canImport(Darwin)
        if registered { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
        #endif
    }
    guard UIFont(name: "LiberationSans", size: 20) != nil else {
        r.record("testFontAvailable", false); return
    }
    r.record("testFontAvailable", true)
    observe()
}

// The resting offset, the content size, the target row, the headers and the rows on screen.
@MainActor
private func capture(_ r: Recorder, _ journal: Journal, _ window: UIWindow, _ view: UIView, target: String) {
    let scroll = descendants(view).compactMap { $0 as? UIScrollView }.first
    r.record("scrollViewFound", scroll != nil)
    if let scroll {
        r.record("offset", [Double(scroll.contentOffset.x), Double(scroll.contentOffset.y)], as: .geometry)
        r.record("contentSize", [Double(scroll.contentSize.width), Double(scroll.contentSize.height)], as: .geometry)
    }
    let rows = journal.onScreen("r", window.bounds)
    let headers = journal.onScreen("h", window.bounds)
    let found = rows.filter { $0.key == target }
    r.record("targetFrame", found, as: found.isEmpty ? .value : .geometry)
    r.record("headerFrames", headers, as: headers.isEmpty ? .value : .geometry)
    r.record("rowsOnScreen", rows.keys.sorted { Int($0.dropFirst()) ?? 0 < Int($1.dropFirst()) ?? 0 })
    r.record("rowFrames", rows, as: rows.isEmpty ? .value : .geometry)
}

private struct Screen: View {
    let journal: Journal

    // Every row is as wide as its two texts need, and the lengths differ from row to row.
    private func title(_ section: Int, _ row: Int) -> String {
        "Entry \(section * 100 + row) " + String(repeating: "m", count: (row * 3 + section * 2) % 9)
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: .sectionHeaders) {
                    ForEach(0..<5, id: \.self) { section in
                        Section {
                            ForEach(1..<9, id: \.self) { row in
                                let number = section * 100 + row
                                HStack(spacing: 14) {
                                    Circle().fill(Color.blue).frame(width: 34, height: 34)
                                    Text(verbatim: title(section, row))
                                    Spacer()
                                    Text(verbatim: "\(row * 7 + section).25")
                                }
                                .padding(.horizontal, 20)
                                .frame(height: 56)
                                .mark("r\(number)", journal)
                                .id(number)
                            }
                        } header: {
                            Text(verbatim: "Group \(section)")
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .mark("h\(section)", journal)
                        }
                    }
                }
            }
            .onAppear { proxy.scrollTo(204, anchor: .center) }
        }
        .font(.custom("LiberationSans", fixedSize: 17))
    }
}

@MainActor
func probe_SwiftUI_ScrollContainers_scroll_to_section_rows_of_different_widths(_ r: Recorder) {
    withTestFace(r) {
        let journal = Journal()
        mounted(Screen(journal: journal).environment(\.locale, Locale(identifier: "en_US"))) { window, view in
            capture(r, journal, window, view, target: "r204")
        }
    }
}
