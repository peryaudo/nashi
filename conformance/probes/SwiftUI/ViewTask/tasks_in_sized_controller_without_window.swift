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

/// Two tasks in a stack, in a controller that is sized and asked for its size but never put in a window.
@MainActor
func probe_SwiftUI_ViewTask_tasks_in_sized_controller_without_window(_ r: Recorder) {
    let journal = Journal(), driver = Driver()
    let root = Stage(driver) { _ in
        VStack(spacing: 0) {
            Text("top").task(priority: .high) { journal.note("plain") }
            Text("bottom").task(id: 8) { journal.note("keyed") }
        }
    }
    let controller = UIHostingController(rootView: root)
    let size = controller.sizeThatFits(in: CGSize(width: 300, height: 300))
    r.record("hasSize", size.width > 0 && size.height > 0)
    r.record("sized", journal.drain().sorted())
    controller.view.bounds = CGRect(x: 0, y: 0, width: 300, height: 300)
    controller.view.setNeedsLayout()
    controller.view.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.15)
    r.record("later", journal.drain().sorted())
}
