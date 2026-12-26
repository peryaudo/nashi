// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    private let lock = ProbeLock()
    private var entries: [String] = []
    private var flag = false
    func note(_ text: String) {
        lock.lock()
        entries.append(text)
        lock.unlock()
    }
    func drain() -> [String] {
        lock.lock()
        defer { lock.unlock() }
        let found = entries
        entries = []
        return found
    }
    var isOpen: Bool {
        get { lock.lock(); defer { lock.unlock() }; return flag }
        set { lock.lock(); flag = newValue; lock.unlock() }
    }
}

@MainActor
private func waiting(_ journal: Journal, _ name: String) async {
    journal.note(name + " start")
    do {
        try await Task.sleep(for: .seconds(30))
        journal.note(name + " slept")
    } catch {
        journal.note(name + (error is CancellationError ? " cancelled " : " failed ") + String(Task.isCancelled))
    }
}

/// What one controller has seen: its callbacks and its actions, apart.
private struct Seen {
    let callbacks = Journal()
    let actions = Journal()

    func record(_ r: Recorder, _ key: String) {
        r.record(key + " callbacks", callbacks.drain())
        r.record(key + " actions", actions.drain().sorted())
    }
}

/// State and nothing that runs when the view goes.
private struct Holding: View {
    let seen: Seen
    @State private var width: CGFloat = 70

    var body: some View {
        Color.blue.frame(width: width, height: 30)
            .onAppear { seen.callbacks.note("holding") }
            .task { await waiting(seen.actions, "holding") }
    }
}

@MainActor
private func size<V: View>(_ root: V) -> UIHostingController<V> {
    let controller = UIHostingController(rootView: root)
    _ = controller.sizeThatFits(in: CGSize(width: 250, height: 250))
    return controller
}

/// What `sizeThatFits` alone starts in a controller outside a window, by what the root holds: no state, no state with
/// `onDisappear`, and `@State` without it.
@MainActor
func probe_SwiftUI_ViewTask_sizing_alone_by_root_content(_ r: Recorder) {
    let text = Seen(), shapes = Seen(), leaving = Seen(), holding = Seen()
    let all = [("text", text), ("shapes", shapes), ("leaving", leaving), ("holding", holding)]
    autoreleasepool {
        let first = size(Text("alone")
            .onAppear { text.callbacks.note("text") }
            .task { await waiting(text.actions, "text") })
        let second = size(HStack(spacing: 0) {
            Color.red.frame(width: 20, height: 20)
                .onAppear { shapes.callbacks.note("shapes") }
                .task(id: "fixed") { await waiting(shapes.actions, "shapes") }
            Color.green.frame(width: 20, height: 20)
        })
        let third = size(Text("leaving")
            .onAppear { leaving.callbacks.note("appeared") }
            .onDisappear { leaving.callbacks.note("disappeared") }
            .task { await waiting(leaving.actions, "leaving") })
        let fourth = size(Holding(seen: holding))
        for (name, seen) in all { seen.record(r, name + " returned") }
        ProbeRunLoop.run(for: 0.15)
        for (name, seen) in all { seen.record(r, name + " later") }
        withExtendedLifetime((first, second, third, fourth)) {}
    }
    ProbeRunLoop.run(for: 0.15)
    for (name, seen) in all { seen.record(r, name + " released") }
}
