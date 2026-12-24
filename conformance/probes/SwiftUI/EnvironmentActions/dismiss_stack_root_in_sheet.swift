// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
private final class Journal {
    var events: [String] = []
    var counts: [String: Int] = [:]
    var seen: [String: [String]] = [:]
    var changes: [String: [String]] = [:]
    var actions: [String: @MainActor () -> Void] = [:]
    var shown: @MainActor () -> Bool = { false }
}

@MainActor
private func withWindow(_ root: UIViewController, _ work: (UIWindow, () -> Void) -> Void) {
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    window.rootViewController = root
    window.makeKeyAndVisible()
    func settle() {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.04)
        window.layoutIfNeeded()
    }
    defer {
        if root.presentedViewController != nil {
            root.dismiss(animated: false)
            settle()
        }
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    settle()
    work(window, settle)
}

private struct Content: View {
    let journal: Journal
    let name: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        journal.counts[name, default: 0] += 1
        let action = dismiss
        journal.actions[name] = { action() }
        return Color.blue.frame(width: 80, height: 40)
            .onAppear { journal.events.append("appear:" + name) }
            .onDisappear { journal.events.append("disappear:" + name) }
    }
}

@MainActor
private func state(_ r: Recorder, _ label: String, _ journal: Journal, _ host: UIViewController) {
    r.record(label + "Shown", journal.shown())
    r.record(label + "Events", journal.events)
    r.record(label + "Counts", journal.counts)
    r.record(label + "Presented", host.presentedViewController != nil)
}

private struct Owner<Modal: View>: View {
    let journal: Journal
    let cover: Bool
    let modal: () -> Modal
    @State private var shown = false

    var body: some View {
        journal.counts["presenter", default: 0] += 1
        let binding = Binding(get: { shown }, set: { next in
            journal.events.append("write:" + String(next))
            shown = next
        })
        let dismissed = { journal.events.append("onDismiss") }
        journal.actions["present"] = { shown = true }
        journal.actions["close"] = { binding.wrappedValue = false }
        journal.shown = { shown }
        let root = Color.red.frame(width: 100, height: 60)
        return Group {
            if cover {
                root.fullScreenCover(isPresented: binding, onDismiss: dismissed, content: modal)
            } else {
                root.sheet(isPresented: binding, onDismiss: dismissed, content: modal)
            }
        }
    }
}

private struct Reader: View {
    let journal: Journal
    let name: String
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        journal.counts[name, default: 0] += 1
        return Color.green.frame(width: 40, height: 20)
    }
}

private struct Plain: View {
    let journal: Journal
    let name: String
    var body: some View {
        journal.counts[name, default: 0] += 1
        return Color.green.frame(width: 40, height: 20)
    }
}

private struct Inner: View {
    let journal: Journal
    @State private var path: [Int] = []

    var body: some View {
        journal.actions["push"] = { path = [1] }
        journal.actions["path"] = { journal.events.append("path:" + String(path.count)) }
        return NavigationStack(path: $path) {
            Content(journal: journal, name: "innerRoot")
                .navigationDestination(for: Int.self) { _ in Content(journal: journal, name: "innerPushed") }
        }
    }
}

private struct Unbound: View {
    let journal: Journal
    let destination: Bool
    @State private var shown = false

    var body: some View {
        journal.actions["cover"] = { shown = true }
        journal.actions["uncover"] = { shown = false }
        let pair = VStack {
                Reader(journal: journal, name: "reader")
                Plain(journal: journal, name: "plain")
        }
        return NavigationStack {
            if destination {
                pair.navigationDestination(for: Int.self) { _ in Color.blue }
            } else {
                pair
            }
        }
        .sheet(isPresented: $shown) { Color.red }
    }
}

@MainActor
private func step(_ r: Recorder, _ label: String, _ action: String, _ journal: Journal,
                  _ settle: () -> Void) {
    journal.actions[action]?()
    settle()
    r.record(label + "Counts", journal.counts)
}

@MainActor
private func unboundCounts(_ r: Recorder, _ prefix: String, _ destination: Bool) {
    let journal = Journal()
    let host = UIHostingController(rootView: Owner(journal: journal, cover: false, modal: {
        Unbound(journal: journal, destination: destination)
    }))
    withWindow(host) { _, settle in
        for action in ["present", "cover", "uncover", "close"] {
            step(r, prefix + action, action, journal, settle)
        }
    }
}

@MainActor
func probe_SwiftUI_EnvironmentActions_dismiss_stack_root_in_sheet(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Owner(journal: journal, cover: false, modal: {
        Inner(journal: journal)
    }))
    withWindow(host) { _, settle in
        journal.actions["present"]?()
        settle()
        settle()
        if false {
            journal.actions["push"]?()
            settle()
            settle()
        }
        journal.events = []
        journal.actions[false ? "innerPushed" : "innerRoot"]?()
        settle()
        settle()
        journal.actions["path"]?()
        state(r, "after", journal, host)
    }

    for destination in [true, false] {
        unboundCounts(r, destination ? "unbound_" : "bare_", destination)
    }
}
