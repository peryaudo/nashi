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

private final class Host<Content: View>: UIHostingController<Content> {
    var journal: Journal?
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        journal?.note("viewDidAppear")
    }
}

@MainActor
private func first<V: View>(_ r: Recorder, _ journal: Journal, _ driver: Driver, _ root: V,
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
    r.record("mounting", journal.drain())
    body(window)
}

private struct Seen: PreferenceKey {
    static let defaultValue = 0
    static func reduce(value: inout Int, nextValue: () -> Int) { value += nextValue() }
}

@MainActor
func probe_SwiftUI_ViewTask_order_task_written_outside_appear(_ r: Recorder) {
    let journal = Journal(), driver = Driver()
    let root = Stage(driver) { value in
        let _ = journal.note("body")
        Color.red.frame(width: 50, height: 50)
            .preference(key: Seen.self, value: 1)
            .onAppear { journal.note("onAppear") }
            .onChange(of: 1, initial: true) { journal.note("onChange") }
            .task {
                journal.note("task first")
                await Task.yield()
                journal.note("task resumed")
            }

    }
    .onPreferenceChange(Seen.self) { journal.note("preference \($0)") }
    first(r, journal, driver, root)
}
