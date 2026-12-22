// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var replace: ((Int) -> Void)?
    var reveal: (() -> Void)?
    var change: (() -> Void)?
    var screenShown = false
    var buttonShown = false
    var listShown = false
    var rowsShown = 0
    var seen: Int?
    var text = ""

    var binding: Binding<String> {
        Binding(get: { self.text }, set: { self.text = $0 })
    }
}

private struct LevelKey: EnvironmentKey {
    static let defaultValue = -1
}

extension EnvironmentValues {
    fileprivate var probeLevel: Int {
        get { self[LevelKey.self] }
        set { self[LevelKey.self] = newValue }
    }
}

private final class Turn: @unchecked Sendable {
    var done = false
}

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func insideSearchField(_ view: UIView) -> Bool {
    var parent = view.superview
    while let current = parent {
        if current is UISearchTextField { return true }
        parent = current.superview
    }
    return false
}

/// Gives what an event left queued time to run before the next reading: eight times a block in turn on the
/// main run loop, a further short run of the loop, then layout.
@MainActor
private func settle(_ window: UIWindow) {
    for _ in 0..<8 {
        let turn = Turn()
        RunLoop.main.perform { turn.done = true }
        ProbeRunLoop.run(until: { turn.done }, timeout: 0.1)
        ProbeRunLoop.run(for: 0.01)
        window.layoutIfNeeded()
    }
}

@MainActor
private func record(_ r: Recorder, _ phase: String, _ window: UIWindow) {
    let views = descendants(window)
    let fields = views.compactMap { $0 as? UISearchTextField }
    r.record(phase + "FieldCount", fields.count)
    r.record(phase + "FieldFrames", fields.map { numbers($0.convert($0.bounds, to: window)) },
             as: fields.isEmpty ? .value : .geometry)
    let images = views.compactMap { $0 as? UIImageView }.filter { insideSearchField($0) }
    let key = phase + "SearchImage"
    r.record(key + "Count", images.count)
    r.record(key + "Frames", images.map { numbers($0.frame) }, as: images.isEmpty ? .value : .geometry)
    r.record(key + "Bounds", images.map { numbers($0.bounds) }, as: images.isEmpty ? .value : .geometry)
    r.record(key + "WindowFrames", images.map { numbers($0.convert($0.bounds, to: window)) },
             as: images.isEmpty ? .value : .geometry)
    r.record(key + "Hidden", images.map { $0.isHidden })
    r.record(key + "Alpha", images.map { Double($0.alpha) })
}

private struct Mark: View {
    let journal: Journal
    @Environment(\.probeLevel) var level

    var body: some View {
        journal.seen = level
        return Text("Go \(level)").onAppear { journal.buttonShown = true }
    }
}

private struct Screen: View {
    let journal: Journal
    @State var loaded = false
    @State var count = 0
    @State var button = false

    var body: some View {
        journal.replace = { rows in
            loaded = true
            count = rows
        }
        journal.reveal = { button = true }
        return NavigationStack {
            content
                .toolbar {
                    ToolbarItem {
                        if button {
                            Button(action: {}, label: { Mark(journal: journal) })
                        }
                    }
                }
                .navigationTitle("Root")
        }
    }

    @ViewBuilder private var content: some View {
        if !loaded {
            ProgressView()
                .onAppear { journal.screenShown = true }
        } else {
            List {
                ForEach(0..<count, id: \.self) { _ in
                    Color.red.frame(height: 44).onAppear { journal.rowsShown += 1 }
                }
            }
            .onAppear { journal.listShown = true }
            .searchable(text: journal.binding)
        }
    }
}

/// Writes the environment value above the whole screen.
private struct Above: View {
    let journal: Journal
    @State var level = 0

    var body: some View {
        journal.change = { level = 1 }
        return Screen(journal: journal).environment(\.probeLevel, level)
    }
}

@MainActor
func probe_SwiftUI_SystemFont_arriving_search_seen_button_then_toolbar_environment(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Above(journal: journal)
        .environment(\.locale, Locale(identifier: "en_US")))
    let originalWindows = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
    let original = originalWindows.count == 1 ? originalWindows.first : nil
    let window = UIWindow(frame: UIScreen.main.bounds)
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
    window.layoutIfNeeded()
    r.record("screenUp", ProbeRunLoop.run(until: { journal.screenShown }, timeout: 0.4))
    settle(window)
    journal.reveal?()
    r.record("buttonAppeared", ProbeRunLoop.run(until: { journal.buttonShown }, timeout: 0.4))
    settle(window)
    r.record("buttonAppearedBeforeList", journal.buttonShown && !journal.listShown)
    journal.replace?(2)
    r.record("listAppeared", ProbeRunLoop.run(until: { journal.listShown }, timeout: 0.4))
    settle(window)
    r.record("rowsAppeared", ProbeRunLoop.run(until: { journal.rowsShown >= 2 }, timeout: 0.4))
    settle(window)
    record(r, "before", window)
    r.record("seenBefore", journal.seen ?? -100)
    journal.change?()
    r.record("changeSeen", ProbeRunLoop.run(until: { journal.seen == 1 }, timeout: 0.2))
    settle(window)
    record(r, "after", window)
    ProbeRunLoop.run(for: 0.2)
    window.layoutIfNeeded()
    record(r, "later", window)
}
