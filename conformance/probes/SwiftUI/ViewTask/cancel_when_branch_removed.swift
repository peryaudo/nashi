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

/// Like `step`, with a mark after each thing the probe does.
@MainActor
private func timed(_ r: Recorder, _ key: String, _ journal: Journal, _ window: UIWindow,
                   _ change: () -> Void) {
    change()
    journal.note("mark written")
    window.layoutIfNeeded()
    journal.note("mark layout")
    ProbeRunLoop.turn()
    journal.note("mark turn")
    settle(window)
    r.record(key, journal.drain())
}

@MainActor
func probe_SwiftUI_ViewTask_cancel_when_branch_removed(_ r: Recorder) {
    let journal = Journal(), driver = Driver()
    let root = Stage(driver, start: 1) { value in
        if value.wrappedValue == 1 {
            Color.red.frame(width: 40, height: 40)
                .onAppear { journal.note("onAppear") }
                .onDisappear { journal.note("onDisappear") }
                .task {
                    journal.note("start \(Task.isCancelled)")
                    await withTaskCancellationHandler {
                        do {
                            try await Task.sleep(for: .seconds(30))
                            journal.note("slept")
                        } catch {
                            journal.note("error \(type(of: error)) cancelled \(Task.isCancelled)")
                        }
                    } onCancel: {
                        journal.note("handler")
                    }
                }
        }
    }
    mounted(driver, root) { window in
        step(r, "mounted", journal, window)
        timed(r, "removed", journal, window) { driver.set(0) }
    }
}
