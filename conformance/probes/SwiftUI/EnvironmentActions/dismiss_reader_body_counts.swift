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
        ProbeRunLoop.run(for: 0.05)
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

private struct Screen: View {
    let journal: Journal
    @State private var shown = false
    @State private var path: [Int] = []

    var body: some View {
        journal.actions["present"] = { shown = true }
        journal.actions["close"] = { shown = false }
        journal.actions["presentPushed"] = { shown = true }
        journal.actions["closePushed"] = { shown = false }
        journal.actions["push"] = { path = [1] }
        journal.actions["pop"] = { path = [] }
        return NavigationStack(path: $path) {
            VStack {
                Reader(journal: journal, name: "reader")
                Plain(journal: journal, name: "plain")
            }
            .navigationDestination(for: Int.self) { _ in
                VStack {
                    Reader(journal: journal, name: "pushedReader")
                    Plain(journal: journal, name: "pushedPlain")
                }
            }
        }
        .sheet(isPresented: $shown) { Color.red }
    }
}

private struct Unbound: View {
    let journal: Journal
    let destination: Bool
    @State private var shown = false

    var body: some View {
        journal.actions["present"] = { shown = true }
        journal.actions["close"] = { shown = false }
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
private func counted<Root: View>(_ r: Recorder, _ prefix: String, _ journal: Journal, _ root: Root,
                                 _ steps: [String]) {
    let host = UIHostingController(rootView: root)
    withWindow(host) { _, settle in
        r.record(prefix + "mounted", journal.counts)
        for step in steps {
            journal.actions[step]?()
            settle()
            r.record(prefix + step, journal.counts)
            r.record(prefix + step + "Presented", host.presentedViewController != nil)
        }
    }
}

@MainActor
func probe_SwiftUI_EnvironmentActions_dismiss_reader_body_counts(_ r: Recorder) {
    let bound = Journal()
    counted(r, "", bound, Screen(journal: bound),
            ["present", "close", "push", "presentPushed", "closePushed", "pop"])
    let unbound = Journal()
    counted(r, "unbound_", unbound, Unbound(journal: unbound, destination: true), ["present", "close"])
    let bare = Journal()
    counted(r, "bare_", bare, Unbound(journal: bare, destination: false), ["present", "close"])
}
