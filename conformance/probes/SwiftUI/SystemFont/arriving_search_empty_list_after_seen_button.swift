// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var replace: ((Int) -> Void)?
    var add: (() -> Void)?
    var reveal: (() -> Void)?
    var screenShown = false
    var buttonShown = false
    var listShown = false
    var rowsShown = 0
    var text = ""

    var binding: Binding<String> {
        Binding(get: { self.text }, set: { self.text = $0 })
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

@MainActor
private func record(_ r: Recorder, _ phase: String, _ window: UIWindow) {
    let views = descendants(window)
    let fields = views.compactMap { $0 as? UISearchTextField }
    r.record(phase + "FieldCount", fields.count)
    r.record(phase + "FieldFrames", fields.map { numbers($0.convert($0.bounds, to: window)) },
             as: fields.isEmpty ? .value : .geometry)
    let images = views.compactMap { $0 as? UIImageView }
    for (name, group) in [("Search", images.filter { insideSearchField($0) }),
                          ("Other", images.filter { !insideSearchField($0) })] {
        let key = phase + name + "Image"
        r.record(key + "Count", group.count)
        r.record(key + "Frames", group.map { numbers($0.frame) }, as: group.isEmpty ? .value : .geometry)
        r.record(key + "Bounds", group.map { numbers($0.bounds) }, as: group.isEmpty ? .value : .geometry)
        r.record(key + "WindowFrames", group.map { numbers($0.convert($0.bounds, to: window)) },
                 as: group.isEmpty ? .value : .geometry)
        r.record(key + "Hidden", group.map { $0.isHidden })
        r.record(key + "Alpha", group.map { Double($0.alpha) })
    }
}

/// Lets what an event left queued run: three blocks in turn on the main run loop, each followed by layout.
@MainActor
private func settle(_ window: UIWindow) {
    for _ in 0..<3 {
        let turn = Turn()
        RunLoop.main.perform { turn.done = true }
        ProbeRunLoop.run(until: { turn.done }, timeout: 0.1)
        window.layoutIfNeeded()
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
        journal.add = { count = 2 }
        journal.reveal = { button = true }
        return NavigationStack {
            content
                .toolbar {
                    ToolbarItem {
                        if button {
                            Button(action: {}, label: { Text("Go").onAppear { journal.buttonShown = true } })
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

@MainActor
func probe_SwiftUI_SystemFont_arriving_search_empty_list_after_seen_button(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Screen(journal: journal)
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
    journal.replace?(0)
    r.record("listAppeared", ProbeRunLoop.run(until: { journal.listShown }, timeout: 0.4))
    settle(window)
    record(r, "arrived", window)
    journal.add?()
    r.record("rowsAppeared", ProbeRunLoop.run(until: { journal.rowsShown >= 2 }, timeout: 0.4))
    settle(window)
    record(r, "after", window)
}
