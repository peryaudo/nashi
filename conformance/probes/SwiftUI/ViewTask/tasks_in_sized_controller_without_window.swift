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
        r.record(key + " onAppear", callbacks.drain())
        r.record(key + " actions", actions.drain().sorted())
    }
}

@MainActor
private func controller(_ seen: Seen) -> UIHostingController<AnyView> {
    UIHostingController(rootView: AnyView(VStack(spacing: 0) {
        Text("top")
            .onAppear { seen.callbacks.note("top") }
            .task(priority: .high) { await waiting(seen.actions, "plain") }
        Text("bottom").task(id: 8) { await waiting(seen.actions, "keyed") }
    }))
}

@MainActor
private func size(_ controller: UIHostingController<AnyView>) {
    _ = controller.sizeThatFits(in: CGSize(width: 300, height: 300))
}

@MainActor
private func lay(_ controller: UIViewController) {
    controller.view.bounds = CGRect(x: 0, y: 0, width: 300, height: 300)
    controller.view.setNeedsLayout()
    controller.view.layoutIfNeeded()
}

/// Which call on a controller that is never put in a window starts its two tasks, and whether releasing it cancels them.
@MainActor
func probe_SwiftUI_ViewTask_tasks_in_sized_controller_without_window(_ r: Recorder) {
    let sizedOnly = Seen(), laidOnly = Seen(), both = Seen()
    autoreleasepool {
        let first = controller(sizedOnly), second = controller(laidOnly), third = controller(both)
        size(first)
        sizedOnly.record(r, "sizeThatFits returned")
        lay(second)
        laidOnly.record(r, "layout returned")
        size(third)
        both.record(r, "both, sizeThatFits returned")
        lay(third)
        both.record(r, "both, layout returned")
        ProbeRunLoop.run(for: 0.15)
        sizedOnly.record(r, "sizeThatFits later")
        laidOnly.record(r, "layout later")
        both.record(r, "both later")
        withExtendedLifetime((first, second, third)) {}
    }
    ProbeRunLoop.run(for: 0.15)
    sizedOnly.record(r, "sizeThatFits released")
    laidOnly.record(r, "layout released")
    both.record(r, "both released")
}
