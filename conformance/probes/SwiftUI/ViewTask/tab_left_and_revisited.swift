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

@MainActor
func probe_SwiftUI_ViewTask_tab_left_and_revisited(_ r: Recorder) {
    let journal = Journal(), driver = Driver()
    let root = Stage(driver) { value in
        let selection = Binding(get: { value.wrappedValue / 10 },
                                set: { value.wrappedValue = $0 * 10 + value.wrappedValue % 10 })
        let key = value.wrappedValue % 10
        TabView(selection: selection) {
            Tab("One", systemImage: "star", value: 0) {
                VStack(spacing: 0) {
                    Color.red
                        .onAppear { journal.note("one appear") }
                        .onDisappear { journal.note("one disappear") }
                        .task { await waiting(journal, "one plain") }
                    Color.green.task(id: key) { await waiting(journal, "one key \(key)") }
                }
            }
            Tab("Two", systemImage: "gear", value: 1) {
                Color.blue
                    .onAppear { journal.note("two appear") }
                    .onDisappear { journal.note("two disappear") }
                    .task { await waiting(journal, "two") }
            }
        }
    }
    mounted(driver, root) { window in
        step(r, "mounted", journal, window, sorted: true)
        step(r, "secondTab", journal, window, sorted: true) { driver.set(10) }
        step(r, "keyWhileAway", journal, window, sorted: true) { driver.set(11) }
        step(r, "firstTab", journal, window, sorted: true) { driver.set(1) }
        step(r, "secondAgain", journal, window, sorted: true) { driver.set(11) }
    }
}
