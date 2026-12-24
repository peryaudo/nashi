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
    @State private var shown = false

    var body: some View {
        journal.actions["push"] = { path = [1] }
        journal.actions["pop"] = { path = [] }
        journal.actions["cover"] = { shown = true }
        journal.actions["uncover"] = { shown = false }
        journal.actions["path"] = { journal.events.append("path:" + String(path.count)) }
        return NavigationStack(path: $path) {
            VStack {
                Content(journal: journal, name: "innerRoot")
                Reader(journal: journal, name: "reader")
                Plain(journal: journal, name: "plain")
            }
            .navigationDestination(for: Int.self) { _ in
                VStack {
                    Content(journal: journal, name: "innerPushed")
                    Reader(journal: journal, name: "pushedReader")
                    Plain(journal: journal, name: "pushedPlain")
                }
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
func probe_SwiftUI_EnvironmentActions_dismiss_stack_pushed_in_sheet(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Owner(journal: journal, cover: false, modal: {
        Inner(journal: journal)
    }))
    withWindow(host) { _, settle in
        step(r, "present", "present", journal, settle)
        step(r, "cover", "cover", journal, settle)
        step(r, "uncover", "uncover", journal, settle)
        step(r, "push", "push", journal, settle)
        step(r, "coverPushed", "cover", journal, settle)
        step(r, "uncoverPushed", "uncover", journal, settle)
        journal.events = []
        step(r, "dismissPushed", "innerPushed", journal, settle)
        journal.actions["path"]?()
        state(r, "after", journal, host)
        step(r, "push_again", "push", journal, settle)
        step(r, "pop", "pop", journal, settle)
        step(r, "close", "close", journal, settle)
    }
}
