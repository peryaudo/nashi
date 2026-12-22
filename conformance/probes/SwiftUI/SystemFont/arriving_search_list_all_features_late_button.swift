// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var show: ((Int, Int) -> Void)?
    var reveal: (() -> Void)?
    var text = ""

    var binding: Binding<String> {
        Binding(get: { self.text }, set: { self.text = $0 })
    }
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

private struct Screen: View {
    let journal: Journal
    @State var stage = 0
    @State var count = 0
    @State var button = false

    var body: some View {
        journal.show = { next, rows in
            stage = next
            count = rows
        }
        journal.reveal = { button = true }
        return NavigationStack {
            content.navigationTitle("Root")
        }
    }

    @ViewBuilder private var content: some View {
        if stage == 0 {
            Text("")
        } else if stage == 1 {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle())
        } else {
            List {
                ForEach(0..<count, id: \.self) { index in NavigationLink(value: index) { Color.red.frame(height: 44) } }
            }
            .navigationDestination(for: Int.self) { _ in EmptyView() }
            .searchable(text: journal.binding)
            .refreshable { }
            .toolbar { ToolbarItem { if button { Button(action: {}, label: { Text("Go") }) } } }
        }
    }
}

@MainActor
func probe_SwiftUI_SystemFont_arriving_search_list_all_features_late_button(_ r: Recorder) {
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
    ProbeRunLoop.run(for: 0.3)
    window.layoutIfNeeded()
    journal.show?(1, 0)
    ProbeRunLoop.run(for: 0.15)
    window.layoutIfNeeded()
    journal.show?(2, 2)
    ProbeRunLoop.run(for: 0.15)
    window.layoutIfNeeded()
    record(r, "arrived", window)
    journal.reveal?()
    ProbeRunLoop.run(for: 0.15)
    window.layoutIfNeeded()
    record(r, "after", window)
}
