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
        journal.actions["select4"] = { selection = 4 }
        journal.actions["select5"] = { selection = 5 }
        journal.actions["select6"] = { selection = 6 }
        journal.actions["select8"] = { selection = 8 }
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
func probe_SwiftUI_TabView_stack_pages_keep_depth_apart(_ r: Recorder) {
    let journal = Journal()
    let root = Owner(journal: journal, selection: 4, root: { selection, revision in
        TabView(selection: selection) {
            Tab("Inbox", systemImage: "bell", value: 4) { Stack(journal: journal, name: "inbox") }
            Tab("Draft", systemImage: "person", value: 5) { Stack(journal: journal, name: "draft") }
        }
    })
    host(root) { window, controller in
        r.record("mounted" + "Events", journal.events)
        r.record("mounted" + "States", journal.states)
        r.record("mounted" + "Frames", journal.frames, as: journal.frames.isEmpty ? .value : .geometry)
        r.record("mounted" + "Insets", journal.insets, as: journal.insets.isEmpty ? .value : .geometry)
        journal.actions["select5"]?()
        settle(window)
        r.record("away" + "Events", journal.events)
        r.record("away" + "States", journal.states)
        r.record("away" + "Frames", journal.frames, as: journal.frames.isEmpty ? .value : .geometry)
        r.record("away" + "Insets", journal.insets, as: journal.insets.isEmpty ? .value : .geometry)
        journal.actions["pushdraft"]?()
        settle(window)
        r.record("pushed" + "Events", journal.events)
        r.record("pushed" + "States", journal.states)
        r.record("pushed" + "Frames", journal.frames, as: journal.frames.isEmpty ? .value : .geometry)
        r.record("pushed" + "Insets", journal.insets, as: journal.insets.isEmpty ? .value : .geometry)
        journal.actions["select4"]?()
        settle(window)
        r.record("back" + "Events", journal.events)
        r.record("back" + "States", journal.states)
        r.record("back" + "Frames", journal.frames, as: journal.frames.isEmpty ? .value : .geometry)
        r.record("back" + "Insets", journal.insets, as: journal.insets.isEmpty ? .value : .geometry)
        journal.actions["select5"]?()
        settle(window)
        r.record("again" + "Events", journal.events)
        r.record("again" + "States", journal.states)
        r.record("again" + "Frames", journal.frames, as: journal.frames.isEmpty ? .value : .geometry)
        r.record("again" + "Insets", journal.insets, as: journal.insets.isEmpty ? .value : .geometry)
        journal.actions.removeAll()
    }
}
