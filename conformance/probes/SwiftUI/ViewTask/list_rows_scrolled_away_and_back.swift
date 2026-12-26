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
    settle(window, 0.04)
    let found = journal.drain()
    r.record(key, sorted ? found.sorted() : found)
}

private struct Row: View {
    let journal: Journal
    let name: String
    var height: CGFloat = 40
    var body: some View {
        Color.red.frame(width: 40, height: height)
            .onAppear { journal.note(name + " appear") }
            .onDisappear { journal.note(name + " disappear") }
            .task { await waiting(journal, name) }
    }
}

@MainActor
private func scrollView(_ view: UIView) -> UIScrollView? {
    if let found = view as? UIScrollView { return found }
    for child in view.subviews {
        if let found = scrollView(child) { return found }
    }
    return nil
}

@MainActor
private func scroll(_ window: UIWindow, to y: CGFloat) {
    guard let found = scrollView(window) else { return }
    found.setContentOffset(CGPoint(x: 0, y: y - found.adjustedContentInset.top), animated: false)
}

@MainActor
func probe_SwiftUI_ViewTask_list_rows_scrolled_away_and_back(_ r: Recorder) {
    let journal = Journal(), driver = Driver()
    let root = Stage(driver) { _ in
        List(0..<40, id: \.self) { item in
            Row(journal: journal, name: "row \(item)", height: 100)
        }
    }
    mounted(driver, root) { window in
        step(r, "mounted", journal, window, sorted: true)
        r.record("scrollViewFound", scrollView(window) != nil)
        step(r, "step1_at500", journal, window, sorted: true) { scroll(window, to: 500) }
        step(r, "step2_at1000", journal, window, sorted: true) { scroll(window, to: 1000) }
        step(r, "step3_at1500", journal, window, sorted: true) { scroll(window, to: 1500) }
        step(r, "step4_at2000", journal, window, sorted: true) { scroll(window, to: 2000) }
        step(r, "step5_at1500", journal, window, sorted: true) { scroll(window, to: 1500) }
        step(r, "step6_at1000", journal, window, sorted: true) { scroll(window, to: 1000) }
        step(r, "step7_at500", journal, window, sorted: true) { scroll(window, to: 500) }
        step(r, "step8_at0", journal, window, sorted: true) { scroll(window, to: 0) }
    }
}
