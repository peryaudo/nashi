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

/// A view whose action writes the next id until the chain has made its writes.
private struct Chain: View {
    let journal: Journal
    let last: Journal
    let writes: Int
    let delayed: Bool
    @State private var current = 0

    var body: some View {
        let shown = current
        let _ = last.note(String(shown))
        Color.red.frame(width: 40, height: 40)
            .task(id: shown) {
                journal.note(String(shown))
                if delayed {
                    do { try await Task.sleep(for: .milliseconds(100)) } catch { return }
                }
                if shown < writes { current = shown + 1 }
            }
    }
}

@MainActor
func probe_SwiftUI_ViewTask_self_written_id_runs(_ r: Recorder) {
    let counts = [2, 4, 6]
    let immediate = counts.map { _ in Journal() }, delayed = counts.map { _ in Journal() }
    let immediateBodies = counts.map { _ in Journal() }, delayedBodies = counts.map { _ in Journal() }
    let driver = Driver()
    let root = Stage(driver) { _ in
        VStack(spacing: 0) {
            Chain(journal: immediate[0], last: immediateBodies[0], writes: counts[0], delayed: false)
            Chain(journal: immediate[1], last: immediateBodies[1], writes: counts[1], delayed: false)
            Chain(journal: immediate[2], last: immediateBodies[2], writes: counts[2], delayed: false)
            Chain(journal: delayed[0], last: delayedBodies[0], writes: counts[0], delayed: true)
            Chain(journal: delayed[1], last: delayedBodies[1], writes: counts[1], delayed: true)
            Chain(journal: delayed[2], last: delayedBodies[2], writes: counts[2], delayed: true)
        }
    }
    mounted(driver, root) { window in
        settle(window, 0.7)
        for (index, count) in counts.enumerated() {
            r.record("atOnce\(count) starts", immediate[index].drain())
            r.record("atOnce\(count) lastBody", immediateBodies[index].drain().last ?? "none")
            r.record("afterSleep\(count) starts", delayed[index].drain())
            r.record("afterSleep\(count) lastBody", delayedBodies[index].drain().last ?? "none")
        }
    }
}
