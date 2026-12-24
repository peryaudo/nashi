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

@MainActor
func probe_SwiftUI_TabView_leaving_and_coming_back_twice(_ r: Recorder) {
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
        r.record("mounted" + "States", journal.states)
        journal.actions["inbox"]?()
        settle(window)
        r.record("changed" + "Events", journal.events)
        r.record("changed" + "Counts", journal.counts)
        r.record("changed" + "States", journal.states)
        journal.actions["select6"]?()
        settle(window)
        r.record("away" + "Events", journal.events)
        r.record("away" + "Counts", journal.counts)
        r.record("away" + "States", journal.states)
        journal.actions["select4"]?()
        settle(window)
        r.record("back" + "Events", journal.events)
        r.record("back" + "Counts", journal.counts)
        r.record("back" + "States", journal.states)
        journal.actions["select6"]?()
        settle(window)
        r.record("again" + "Events", journal.events)
        r.record("again" + "Counts", journal.counts)
        r.record("again" + "States", journal.states)
        journal.actions.removeAll()
    }
}
