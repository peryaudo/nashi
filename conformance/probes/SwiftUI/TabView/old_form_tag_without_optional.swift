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
    @State var selection: Int?
    @State var revision = 0
    let root: (Binding<Int?>, Int) -> Root

    var body: some View {
        journal.counts["owner", default: 0] += 1
        let binding = Binding(get: { selection }, set: { next in
            journal.events.append("write:" + String(describing: next))
            selection = next
        })
        journal.actions["revise"] = { revision += 1 }
        journal.actions["select2"] = { selection = 2 }
        return root(binding, revision)
    }
}

private struct PlainOwner: View {
    let journal: Journal
    @State var selection = 1

    var body: some View {
        journal.counts["owner", default: 0] += 1
        let binding = Binding(get: { selection }, set: { next in
            journal.events.append("write:" + String(describing: next))
            selection = next
        })
        journal.actions["select2"] = { selection = 2 }
        return TabView(selection: binding) {
            Page(journal: journal, name: "one").tabItem { Text("One") }.tag(1)
            Page(journal: journal, name: "two").tabItem { Text("Two") }.tag(2, includeOptional: false)
        }
    }
}

@MainActor
func probe_SwiftUI_TabView_old_form_tag_without_optional(_ r: Recorder) {
    let journal = Journal()
    let root = Owner(journal: journal, selection: 1, root: { selection, revision in
        TabView(selection: selection) {
            Page(journal: journal, name: "one").tabItem { Text("One") }.tag(1)
            Page(journal: journal, name: "two").tabItem { Text("Two") }.tag(2, includeOptional: false)
        }
    })
    host(root) { window, controller in
        r.record("mounted" + "Events", journal.events)
        r.record("mounted" + "Counts", journal.counts)
        journal.actions["select2"]?()
        settle(window)
        r.record("step0" + "Events", journal.events)
        r.record("step0" + "Counts", journal.counts)
        journal.actions.removeAll()
    }
    let plain = Journal()
    host(PlainOwner(journal: plain)) { window, controller in
        r.record("plainMountedEvents", plain.events)
        r.record("plainMountedCounts", plain.counts)
        plain.actions["select2"]?()
        settle(window)
        r.record("plainSelectedEvents", plain.events)
        r.record("plainSelectedCounts", plain.counts)
        plain.actions.removeAll()
    }
}
