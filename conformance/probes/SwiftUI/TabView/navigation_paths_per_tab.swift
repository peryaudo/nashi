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

private struct Stack: View {
    let journal: Journal
    let name: String
    @State private var path: [Int] = []
    var body: some View {
        journal.actions["push" + name] = { path.append(1) }
        journal.states[name + "Depth"] = path.count
        return NavigationStack(path: $path) {
            Page(journal: journal, name: name)
                .navigationTitle(name)
                .navigationDestination(for: Int.self) { _ in Page(journal: journal, name: name + "Detail") }
        }
    }
}

@MainActor
func probe_SwiftUI_TabView_navigation_paths_per_tab(_ r: Recorder) {
    let journal = Journal()
    let root = Owner(journal: journal, selection: 1, root: { selection, revision in
        TabView(selection: selection) {
            Tab("One", systemImage: "star", value: 1) { Stack(journal: journal, name: "first") }
            Tab("Two", systemImage: "gear", value: 2) { Stack(journal: journal, name: "second") }
        }
    })
    host(root) { window, controller in
        r.record("mounted" + "Events", journal.events)
        r.record("mounted" + "States", journal.states)
        journal.actions["pushfirst"]?()
        settle(window)
        r.record("pushed" + "Events", journal.events)
        r.record("pushed" + "States", journal.states)
        journal.actions["select2"]?()
        settle(window)
        r.record("away" + "Events", journal.events)
        r.record("away" + "States", journal.states)
        journal.actions["select1"]?()
        settle(window)
        r.record("back" + "Events", journal.events)
        r.record("back" + "States", journal.states)
        journal.actions.removeAll()
    }
}
