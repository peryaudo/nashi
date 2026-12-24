// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var events: [String] = []
    var counts: [String: Int] = [:]
    var frames: [String: [Double]] = [:]
    var insets: [String: [Double]] = [:]
    var states: [String: Int] = [:]
    var actions: [String: () -> Void] = [:]
}

private struct Marker: View {
    let journal: Journal
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            let inset = proxy.safeAreaInsets
            let _ = journal.frames[name] = [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
            let _ = journal.insets[name] = [Double(inset.top), Double(inset.leading), Double(inset.bottom), Double(inset.trailing)]
            Color.clear
        }
    }
}

private struct Page: View {
    let journal: Journal
    let name: String
    var revision = 0
    @State private var counter = 0

    var body: some View {
        journal.counts[name, default: 0] += 1
        journal.states[name] = counter * 100 + revision
        journal.actions[name] = { counter += 1 }
        return Color.red
            .background { Marker(journal: journal, name: name) }
            .onAppear { journal.events.append("appear:" + name) }
            .onDisappear { journal.events.append("disappear:" + name) }
    }
}

@MainActor
private func subtree(_ view: UIView) -> [UIView] {
    if view.isHidden || view.alpha < 0.01 { return [] }
    return [view] + view.subviews.flatMap { subtree($0) }
}

@MainActor
private func windowRect(_ view: UIView, _ window: UIWindow) -> [Double] {
    let rect = view.convert(view.bounds, to: window)
    return [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

private struct Mark {
    let text: String
    let center: [Double]
}

// Two layers of a mark may stand less than a point apart: one mark, midway between them.
// The contents under test draw no label and no image view.
@MainActor
private func distinct(_ marks: [Mark]) -> [Mark] {
    var groups: [[Mark]] = []
    for mark in marks {
        if let index = groups.firstIndex(where: { $0.contains { $0.text == mark.text && abs($0.center[0] - mark.center[0]) < 1 && abs($0.center[1] - mark.center[1]) < 1 } }) {
            groups[index].append(mark)
        } else {
            groups.append([mark])
        }
    }
    let merged = groups.map { group -> Mark in
        let center = (0...1).map { axis -> Double in
            let places = group.map { $0.center[axis] }
            return (places.min()! + places.max()!) / 2
        }
        return Mark(text: group[0].text, center: center)
    }
    return merged.sorted { ($0.center[0], $0.center[1], $0.text) < ($1.center[0], $1.center[1], $1.text) }
}

@MainActor
private func recordLabels(_ r: Recorder, _ key: String, _ window: UIWindow) {
    let marks = distinct(subtree(window).compactMap { view -> Mark? in
        guard let label = view as? UILabel, let text = label.text, !text.isEmpty else { return nil }
        let rect = windowRect(label, window)
        return Mark(text: text, center: [rect[0] + rect[2] / 2, rect[1] + rect[3] / 2])
    })
    r.record(key + "Labels", marks.map { $0.text })
    r.record(key + "LabelCenters", marks.map { $0.center }, as: marks.isEmpty ? .value : .geometry)
}

@MainActor
private func recordImages(_ r: Recorder, _ key: String, _ window: UIWindow) {
    let marks = distinct(subtree(window).compactMap { view -> Mark? in
        guard let imageView = view as? UIImageView, let image = imageView.image else { return nil }
        let rect = windowRect(imageView, window)
        let size = String(Int(rect[2].rounded())) + "x" + String(Int(rect[3].rounded()))
        return Mark(text: size + " mode " + String(image.renderingMode.rawValue), center: [rect[0] + rect[2] / 2, rect[1] + rect[3] / 2])
    })
    r.record(key + "Images", marks.map { $0.text })
    r.record(key + "ImageCenters", marks.map { $0.center }, as: marks.isEmpty ? .value : .geometry)
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
    window.layoutIfNeeded()
}

@MainActor
private func host<V: View>(_ root: V, style: UIUserInterfaceStyle = .light,
                           _ body: (UIWindow, UIViewController) -> Void) {
    let controller = UIHostingController(rootView: root)
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = style
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    settle(window)
    body(window, controller)
}

private struct Owner<Root: View>: View {
    let journal: Journal
    @State var selection: Int
    @State var revision = 0
    let root: (Binding<Int>, Int) -> Root

    var body: some View {
        journal.counts["owner", default: 0] += 1
        let binding = Binding(get: { selection }, set: { next in
            journal.events.append("write:" + String(describing: next))
            selection = next
        })
        journal.actions["revise"] = { revision += 1 }
        journal.actions["select1"] = { selection = 1 }
        journal.actions["select2"] = { selection = 2 }
        journal.actions["select3"] = { selection = 3 }
        journal.actions["select9"] = { selection = 9 }
        return root(binding, revision)
    }
}

private struct TaggedInside: View {
    let journal: Journal

    var body: some View {
        Page(journal: journal, name: "home").tag(2).badge(3)
    }
}

@MainActor
func probe_SwiftUI_TabView_old_form_modifier_order(_ r: Recorder) {
    let journal = Journal()
    let root = Owner(journal: journal, selection: 1, root: { selection, revision in
        TabView(selection: selection) {
            Page(journal: journal, name: "one").tag(1).badge(4).badge(6).tabItem { Text("One") }
            Page(journal: journal, name: "two").badge(5).tabItem { Text("Two") }.tag(2).tag(3)
        }
    })
    host(root) { window, controller in
        r.record("mounted" + "Events", journal.events)
        recordLabels(r, "mounted", window)
        journal.actions["select2"]?()
        settle(window)
        r.record("step0" + "Events", journal.events)
        recordLabels(r, "step0", window)
        journal.actions["select3"]?()
        settle(window)
        r.record("step1" + "Events", journal.events)
        recordLabels(r, "step1", window)
        journal.actions.removeAll()
    }
    let inner = Journal()
    let nested = Owner(journal: inner, selection: 1, root: { selection, revision in
        TabView(selection: selection) {
            Page(journal: inner, name: "one").tabItem { Text("One") }.tag(1)
            TaggedInside(journal: inner).tabItem { Text("Home") }
        }
    })
    host(nested) { window, controller in
        r.record("insideMountedEvents", inner.events)
        recordLabels(r, "insideMounted", window)
        inner.actions["select2"]?()
        settle(window)
        r.record("insideSelectedEvents", inner.events)
        recordLabels(r, "insideSelected", window)
        inner.actions.removeAll()
    }
}
