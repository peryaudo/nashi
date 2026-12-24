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

// The public accessibility action of the element with this label: no public call delivers a touch.
@MainActor
private func activate(_ r: Recorder, _ key: String, _ label: String, _ window: UIWindow) {
    let found = elements(window).filter { $0.accessibilityLabel == label }
    r.record(key + "Matches", found.count)
    r.record(key + "Returned", found.first?.accessibilityActivate())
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
        journal.actions["select4"] = { selection = 4 }
        journal.actions["select5"] = { selection = 5 }
        journal.actions["select6"] = { selection = 6 }
        journal.actions["select8"] = { selection = 8 }
        return root(binding, revision)
    }
}

@MainActor
func probe_SwiftUI_TabView_activating_third_entry_writes(_ r: Recorder) {
    let journal = Journal()
    let root = Owner(journal: journal, selection: 4, root: { selection, revision in
        TabView(selection: selection) {
            Tab("Inbox", systemImage: "bell", value: 4) { Page(journal: journal, name: "inbox") }
            Tab("Draft", systemImage: "person", value: 5) { Page(journal: journal, name: "draft") }
            Tab("Sent", systemImage: "heart", value: 6) { Page(journal: journal, name: "sent") }
        }
    })
    host(root) { window, controller in
        r.record("mounted" + "Events", journal.events)
        r.record("mounted" + "Counts", journal.counts)
        activate(r, "tap0", "Sent", window)
        settle(window)
        r.record("tap0" + "Events", journal.events)
        r.record("tap0" + "Counts", journal.counts)
        activate(r, "tap1", "Draft", window)
        settle(window)
        r.record("tap1" + "Events", journal.events)
        r.record("tap1" + "Counts", journal.counts)
        activate(r, "tap2", "Draft", window)
        settle(window)
        r.record("tap2" + "Events", journal.events)
        r.record("tap2" + "Counts", journal.counts)
        journal.actions.removeAll()
    }
}
