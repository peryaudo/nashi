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

/// Equal when the numbers are at most one apart, whatever the tag.
private struct Near: Equatable {
    let number: Int
    let tag: Int
    static func == (lhs: Near, rhs: Near) -> Bool { abs(lhs.number - rhs.number) <= 1 }
}

@MainActor
func probe_SwiftUI_ViewTask_id_custom_equality(_ r: Recorder) {
    let journal = Journal(), driver = Driver()
    let root = Stage(driver) { value in
        let key = Near(number: value.wrappedValue / 10, tag: value.wrappedValue % 10)
        Color.red.frame(width: 40, height: 40)
            .task(id: key) { await waiting(journal, "key \(key.number) tag \(key.tag)") }
    }
    mounted(driver, root) { window in
        step(r, "mounted", journal, window)
        step(r, "tagOnly", journal, window) { driver.set(5) }
        step(r, "upOne", journal, window) { driver.set(16) }
        step(r, "upAnother", journal, window) { driver.set(27) }
        step(r, "farAway", journal, window) { driver.set(98) }
    }
}
