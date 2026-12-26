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
private final class Driver {
    var set: (Int) -> Void = { _ in }
    var end: () -> Void = {}
}

/// One number of state that the probe writes from outside, and the views made of it.
private struct Stage<Content: View>: View {
    let driver: Driver
    let content: (Binding<Int>) -> Content
    @State private var value: Int
    @State private var alive = true
    init(_ driver: Driver, start: Int = 0, @ViewBuilder content: @escaping (Binding<Int>) -> Content) {
        self.driver = driver
        self.content = content
        _value = State(initialValue: start)
    }
    var body: some View {
        driver.set = { value = $0 }
        driver.end = { alive = false }
        return Group {
            if alive { content($value) }
        }
    }
}

@MainActor
private func settle(_ window: UIWindow, _ seconds: TimeInterval = 0.1) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: seconds)
    window.layoutIfNeeded()
}

@MainActor
private func mounted<V: View>(_ driver: Driver, _ root: V, animations: Bool = false,
                              _ body: (UIWindow) -> Void) {
    let controller = UIHostingController(rootView: root)
    let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let enabled = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(animations)
    defer {
        driver.end()
        settle(window, 0.05)
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(enabled)
    }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    settle(window)
    body(window)
}

@MainActor
private func step(_ r: Recorder, _ key: String, _ journal: Journal, _ window: UIWindow,
                  sorted: Bool = false, _ change: () -> Void = {}) {
    change()
    settle(window)
    let found = journal.drain()
    r.record(key, sorted ? found.sorted() : found)
}

/// Waits without looking at the caller's cancellation.
private func pause(_ milliseconds: Int) async {
    await Task.detached { try? await Task.sleep(for: .milliseconds(milliseconds)) }.value
}

private struct Child: View {
    let journal: Journal
    @State private var number = 1
    var body: some View {
        journal.note("child body \(number)")
        return Color.red.frame(width: 40, height: 40)
            .task {
                journal.note("starts with \(number)")
                await pause(300)
                number += 5
                journal.note("wrote \(number)")
            }
    }
}

@MainActor
func probe_SwiftUI_ViewTask_ignored_cancellation_writes_own_state(_ r: Recorder) {
    let journal = Journal(), driver = Driver()
    let root = Stage(driver, start: 1) { value in
        if value.wrappedValue == 1 { Child(journal: journal) }
    }
    mounted(driver, root) { window in
        r.record("mounted", journal.drain())
        step(r, "removed", journal, window) { driver.set(0) }
        settle(window, 0.25)
        r.record("finishedWhileGone", journal.drain())
        step(r, "putBack", journal, window) { driver.set(1) }
    }
}
