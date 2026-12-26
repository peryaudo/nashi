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
func probe_SwiftUI_ViewTask_task_in_controller_without_window(_ r: Recorder) {
    let journal = Journal(), driver = Driver()
    let root = Stage(driver, start: 3) { value in
        let current = value.wrappedValue
        Color.red.frame(width: 40, height: 40)
            .onAppear { journal.note("onAppear") }
            .onDisappear { journal.note("onDisappear") }
            .task { journal.note("task") }
            .task(id: current) { await waiting(journal, "id \(current)") }
    }
    autoreleasepool {
        let controller = UIHostingController(rootView: root)
        controller.view.frame = CGRect(x: 0, y: 0, width: 200, height: 200)
        controller.view.layoutIfNeeded()
        r.record("laidOut", journal.drain())
        ProbeRunLoop.run(for: 0.15)
        r.record("later", journal.drain())
        driver.set(4)
        ProbeRunLoop.run(for: 0.1)
        r.record("written", journal.drain())
        controller.view.setNeedsLayout()
        controller.view.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.1)
        r.record("laidOutAgain", journal.drain())
    }
    ProbeRunLoop.run(for: 0.15)
    r.record("released", journal.drain())
}
