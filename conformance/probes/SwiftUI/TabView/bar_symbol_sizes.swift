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

// The bar's titles, badges and images: the contents under test draw no label and no image view.
@MainActor
private func distinct(_ marks: [Mark]) -> [Mark] {
    var seen: Set<String> = []
    var kept: [Mark] = []
    for mark in marks {
        let key = mark.text + "@" + String(Int(mark.center[0].rounded())) + "," + String(Int(mark.center[1].rounded()))
        if seen.insert(key).inserted { kept.append(mark) }
    }
    return kept.sorted { ($0.center[0], $0.center[1], $0.text) < ($1.center[0], $1.center[1], $1.text) }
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
private func elements(_ view: UIView, _ depth: Int = 0) -> [UIView] {
    if view.isHidden || view.alpha < 0.01 || depth > 40 { return [] }
    if view.isAccessibilityElement { return [view] }
    if let listed = view.accessibilityElements, !listed.isEmpty {
        return listed.flatMap { element in (element as? UIView).map { elements($0, depth + 1) } ?? [] }
    }
    let count = view.accessibilityElementCount()
    if count != NSNotFound, count > 0 {
        return (0..<min(count, 100)).flatMap { index in
            (view.accessibilityElement(at: index) as? UIView).map { elements($0, depth + 1) } ?? []
        }
    }
    return view.subviews.flatMap { elements($0, depth + 1) }
}

@MainActor
private func traitNames(_ traits: UIAccessibilityTraits) -> [String] {
    let known: [(UIAccessibilityTraits, String)] = [(.button, "button"), (.selected, "selected"), (.image, "image"),
        (.staticText, "staticText"), (.header, "header"), (.tabBar, "tabBar"), (.notEnabled, "notEnabled"), (.link, "link")]
    return known.filter { traits.contains($0.0) }.map { $0.1 }
}

@MainActor
private func recordElements(_ r: Recorder, _ key: String, _ window: UIWindow) {
    let found = elements(window)
    r.record(key + "ElementLabels", found.map { $0.accessibilityLabel ?? "" })
    r.record(key + "ElementValues", found.map { $0.accessibilityValue ?? "" })
    r.record(key + "ElementTraits", found.map { traitNames($0.accessibilityTraits) })
    let frames = found.map { view -> [Double] in
        let rect = view.accessibilityFrame
        return [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
    }
    r.record(key + "ElementFrames", frames, as: frames.isEmpty ? .value : .geometry)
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

@MainActor
private func perItem(_ marks: [Mark]) -> [Mark] {
    var kept: [Mark] = []
    for mark in marks where !kept.contains(where: { $0.text == mark.text && abs($0.center[0] - mark.center[0]) < 2 && abs($0.center[1] - mark.center[1]) < 2 }) {
        kept.append(mark)
    }
    return kept
}

@MainActor
private func recordItems(_ r: Recorder, _ key: String, _ window: UIWindow) {
    let titles = perItem(distinct(subtree(window).compactMap { view -> Mark? in
        guard let label = view as? UILabel, let text = label.text, !text.isEmpty else { return nil }
        let rect = windowRect(label, window)
        return Mark(text: text, center: [rect[0] + rect[2] / 2, rect[1] + rect[3] / 2])
    }))
    r.record(key + "Titles", titles.map { $0.text })
    r.record(key + "TitleRows", titles.map { $0.center[1] }, as: titles.isEmpty ? .value : .geometry)
    let images = perItem(distinct(subtree(window).compactMap { view -> Mark? in
        guard let imageView = view as? UIImageView, imageView.image != nil else { return nil }
        let rect = windowRect(imageView, window)
        let size = String(Int(rect[2].rounded())) + "x" + String(Int(rect[3].rounded()))
        return Mark(text: size, center: [rect[0] + rect[2] / 2, rect[1] + rect[3] / 2])
    }))
    r.record(key + "ImageSizes", images.map { $0.text })
    r.record(key + "ImageCenters", images.map { $0.center }, as: images.isEmpty ? .value : .geometry)
}

private let symbols: [String] = [
    "star", "star.fill", "gear", "gear.fill", "house", "house.fill", "bell", "bell.fill",
    "person", "person.fill", "heart", "heart.fill", "magnifyingglass", "magnifyingglass.fill", "bookmark", "bookmark.fill",
    "folder", "folder.fill", "clock", "clock.fill", "map", "map.fill", "cart", "cart.fill",
    "calendar", "calendar.fill", "envelope", "envelope.fill", "message", "message.fill", "list.bullet", "list.bullet.fill",
    "photo", "photo.fill", "camera", "camera.fill", "doc", "doc.fill", "tray", "tray.fill",
    "plus.circle", "plus.circle.fill", "trash", "trash.fill", "paperplane", "paperplane.fill", "flag", "flag.fill",
]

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

@MainActor
func probe_SwiftUI_TabView_bar_symbol_sizes(_ r: Recorder) {
    let journal = Journal()
    let root = Owner(journal: journal, selection: 1, root: { selection, revision in
        TabView(selection: selection) {
            Tab("One", systemImage: symbols[revision * 4], value: 1) { Color.red }
            Tab("Two", systemImage: symbols[revision * 4 + 1], value: 2) { Color.red }
            Tab("Three", systemImage: symbols[revision * 4 + 2], value: 3) { Color.red }
            Tab("Four", systemImage: symbols[revision * 4 + 3], value: 4) { Color.red }
        }
    })
    host(root) { window, controller in
        recordItems(r, "four", window)
        var sizes: [String: [Double]] = [:]
        for group in 0..<(symbols.count / 4) {
            if group > 0 {
                journal.actions["revise"]?()
                window.layoutIfNeeded()
                ProbeRunLoop.run(for: 0.02)
                window.layoutIfNeeded()
            }
            let images = perItem(distinct(subtree(window).compactMap { view -> Mark? in
                guard let imageView = view as? UIImageView, imageView.image != nil else { return nil }
                let rect = windowRect(imageView, window)
                return Mark(text: String(rect[2]) + " " + String(rect[3]), center: [rect[0] + rect[2] / 2, rect[1] + rect[3] / 2])
            }))
            // A name without an image would shift the others, so a group that lacks one is recorded by position.
            for (index, image) in images.enumerated() {
                let name = images.count == 4 ? symbols[group * 4 + index] : "group" + String(group) + "-" + String(index)
                sizes[name] = image.text.split(separator: " ").compactMap { Double($0) }
            }
        }
        r.record("symbolSizes", sizes, as: sizes.isEmpty ? .value : .geometry)
        journal.actions.removeAll()
    }
}
