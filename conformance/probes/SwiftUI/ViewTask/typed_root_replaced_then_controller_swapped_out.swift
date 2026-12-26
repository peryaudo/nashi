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

private struct Panel: View {
    let journal: Journal
    let label: String
    let shown: Bool
    var body: some View {
        if shown {
            Text(label)
                .task { await waiting(journal, "plain " + label) }
                .task(id: 5) { await waiting(journal, "keyed " + label) }
        }
    }
}

@MainActor
private func turns(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
}

/// A new root of the same type, then another controller as the window's root.
@MainActor
func probe_SwiftUI_ViewTask_typed_root_replaced_then_controller_swapped_out(_ r: Recorder) {
    let journal = Journal()
    let controller = UIHostingController(rootView: Panel(journal: journal, label: "old", shown: true))
    let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
    }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    turns(window)
    r.record("mounted", journal.drain().sorted())
    controller.rootView = Panel(journal: journal, label: "new", shown: true)
    turns(window)
    r.record("replaced", journal.drain().sorted())
    window.rootViewController = UIViewController()
    turns(window)
    r.record("swappedOut", journal.drain().sorted())
    window.rootViewController = controller
    turns(window)
    r.record("swappedIn", journal.drain().sorted())
    controller.rootView = Panel(journal: journal, label: "new", shown: false)
    turns(window)
    r.record("emptied", journal.drain().sorted())
}
