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

private final class Host<Content: View>: UIHostingController<Content> {
    var journal: Journal?
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        journal?.note("viewDidAppear")
    }
}

@MainActor
private func first<V: View>(_ r: Recorder, _ journal: Journal, _ driver: Driver, _ root: V,
                            _ names: [String],
                            _ body: (UIWindow) -> Void = { _ in }) {
    let controller = Host(rootView: root)
    controller.journal = journal
    let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let enabled = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        driver.end()
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(enabled)
    }
    journal.note("mark made")
    window.rootViewController = controller
    window.makeKeyAndVisible()
    journal.note("mark visible")
    window.layoutIfNeeded()
    journal.note("mark layout")
    ProbeRunLoop.turn()
    journal.note("mark turn")
    ProbeRunLoop.run(for: 0.1)
    journal.note("mark run")
    split(r, "mounting", journal.drain(), names)
    body(window)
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

/// Like `step`, with a mark after each thing the probe does.
@MainActor
private func timed(_ r: Recorder, _ key: String, _ journal: Journal, _ window: UIWindow,
                   _ names: [String], _ change: () -> Void) {
    change()
    journal.note("mark written")
    window.layoutIfNeeded()
    journal.note("mark layout")
    ProbeRunLoop.turn()
    journal.note("mark turn")
    settle(window)
    split(r, key, journal.drain(), names)
}

/// One record for each task, holding its own entries and the marks, since the tasks may be served in any order.
@MainActor
private func split(_ r: Recorder, _ key: String, _ found: [String], _ names: [String]) {
    for name in names {
        r.record(key + " " + name, found.filter { $0.hasPrefix(name + " ") || $0.hasPrefix("mark ") })
    }
}

@MainActor
func probe_SwiftUI_ViewTask_nested_and_sibling_task_timing(_ r: Recorder) {
    let journal = Journal(), driver = Driver()
    let root = Stage(driver, start: 1) { value in
        if value.wrappedValue == 1 {
            VStack(spacing: 0) {
                VStack(spacing: 0) {
                    Color.red.frame(width: 40, height: 40).task { await waiting(journal, "child") }
                }
                .task { await waiting(journal, "parent") }
                Color.blue.frame(width: 40, height: 40).task { await waiting(journal, "second") }
                Color.green.frame(width: 40, height: 40).task { await waiting(journal, "third") }
            }
            .task { await waiting(journal, "outer") }
        }
    }
    let names = ["child", "parent", "second", "third", "outer"]
    first(r, journal, driver, root, names) { window in
        timed(r, "removed", journal, window, names) { driver.set(0) }
    }
}
