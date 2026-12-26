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

@MainActor
func probe_SwiftUI_ViewTask_cancel_on_root_replacement_and_release(_ r: Recorder) {
    let journal = Journal()
    let controller = UIHostingController(rootView: AnyView(
        Color.red.frame(width: 40, height: 40).task { await waiting(journal, "first") }))
    let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
    let original = scene?.keyWindow
    var window: UIWindow? = UIWindow(frame: UIScreen.main.bounds)
    defer { original?.makeKey() }
    window?.rootViewController = controller
    window?.makeKeyAndVisible()
    window?.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
    r.record("mounted", journal.drain())
    controller.rootView = AnyView(
        Color.blue.frame(width: 60, height: 60).task { await waiting(journal, "second") })
    window?.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
    r.record("replaced", journal.drain())
    window?.isHidden = true
    ProbeRunLoop.run(for: 0.1)
    r.record("hidden", journal.drain())
    window?.rootViewController = nil
    window = nil
    ProbeRunLoop.run(for: 0.1)
    r.record("removed", journal.drain())
    controller.rootView = AnyView(EmptyView())
}
