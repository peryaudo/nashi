// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var frames: [String: [Double]] = [:]
    var focus: (@MainActor () -> Void)?
}

// Records the global frame and then the safe area insets (top, leading, bottom, trailing).
private struct Reader: View {
    let journal: Journal
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            let insets = proxy.safeAreaInsets
            let _ = journal.frames[name] = [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height),
                Double(insets.top), Double(insets.leading), Double(insets.bottom), Double(insets.trailing)]
            Color.clear
        }
    }
}

private extension View {
    func measured(_ name: String, _ journal: Journal) -> some View {
        background { Reader(journal: journal, name: name) }
    }
}

private let red = Color(.sRGB, red: 1, green: 0, blue: 0)
private let green = Color(.sRGB, red: 0, green: 1, blue: 0)
private let blue = Color(.sRGB, red: 0, green: 0, blue: 1)

@MainActor
private func observe<V: View>(_ r: Recorder, _ key: String, points: [CGPoint] = [],
                              _ make: (Journal) -> V) {
    let journal = Journal()
    let window = UIWindow(frame: UIScreen.main.bounds)
    let host = UIHostingController(rootView: make(journal).environment(\.locale, Locale(identifier: "en_US")))
    window.rootViewController = host
    window.makeKeyAndVisible()
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
    r.record(key + ".frames", journal.frames, as: .geometry)
    if !points.isEmpty {
        r.samples(key + ".pixels", host.view, size: host.view.bounds.size, points: points)
    }
}

@MainActor
private func bars(_ view: UIView) -> [UIView] {
    let own: [UIView] = view is UINavigationBar || String(describing: type(of: view)).hasSuffix("TabBar") ? [view] : []
    return own + view.subviews.flatMap { bars($0) }
}

// As `observe`, with the frame in the window of each navigation bar and tab bar.
@MainActor
private func observeBars<V: View>(_ r: Recorder, _ key: String, _ make: (Journal) -> V) {
    let journal = Journal()
    let window = UIWindow(frame: UIScreen.main.bounds)
    let host = UIHostingController(rootView: make(journal).environment(\.locale, Locale(identifier: "en_US")))
    window.rootViewController = host
    window.makeKeyAndVisible()
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.08)
    window.layoutIfNeeded()
    r.record(key + ".frames", journal.frames, as: .geometry)
    let found: [[Double]] = bars(window).map { bar -> [Double] in
        let frame = bar.convert(bar.bounds, to: window)
        return [Double(frame.minX), Double(frame.minY), Double(frame.width), Double(frame.height)]
    }
    r.record(key + ".barCount", found.count)
    if !found.isEmpty { r.record(key + ".bars", found, as: .geometry) }
}

@MainActor
func probe_SwiftUI_SafeAreaInsets_padding_accumulates_with_device(_ r: Recorder) {
    observe(r, "one") { journal in Reader(journal: journal, name: "view").safeAreaPadding(.bottom, 20) }
    observe(r, "larger") { journal in Reader(journal: journal, name: "view").safeAreaPadding(.bottom, 50) }
    observe(r, "two") { journal in
        Reader(journal: journal, name: "view").safeAreaPadding(.bottom, 20).safeAreaPadding(.bottom, 30)
    }
    observe(r, "negative") { journal in
        red.measured("view", journal).safeAreaPadding(.bottom, -20).measured("result", journal)
    }
    observe(r, "negativeSide") { journal in
        red.measured("view", journal).safeAreaPadding(.horizontal, -15).measured("result", journal)
    }
    observeBars(r, "navigation.inset") { journal in
        NavigationStack {
            red.measured("view", journal).navigationTitle("Title")
        }
        .measured("container", journal)
        .safeAreaInset(edge: .bottom, spacing: 0) { blue.frame(height: 50).measured("inset", journal) }
    }
    observeBars(r, "navigation.padding") { journal in
        NavigationStack {
            red.measured("view", journal).navigationTitle("Title")
        }
        .measured("container", journal)
        .safeAreaPadding(.bottom, 50)
    }
    observeBars(r, "tab.inset") { journal in
        TabView {
            red.measured("view", journal).tabItem { Text("One") }
        }
        .measured("container", journal)
        .safeAreaInset(edge: .bottom, spacing: 0) { blue.frame(height: 50).measured("inset", journal) }
    }
    observeBars(r, "tab.padding") { journal in
        TabView {
            red.measured("view", journal).tabItem { Text("One") }
        }
        .measured("container", journal)
        .safeAreaPadding(.bottom, 50)
    }
}
