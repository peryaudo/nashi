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

private final class Dial: @unchecked Sendable {
    private let lock = ProbeLock()
    private var stored: Double?
    private var used = false
    var fraction: Double? {
        get { lock.lock(); defer { lock.unlock() }; return stored }
        set { lock.lock(); stored = newValue; lock.unlock() }
    }
    var asked: Bool {
        get { lock.lock(); defer { lock.unlock() }; return used }
        set { lock.lock(); used = newValue; lock.unlock() }
    }
}

/// An animation that stands at the fraction the probe sets and ends when there is none.
private struct Freeze: CustomAnimation {
    let id: Int
    let dial: Dial
    static func == (lhs: Freeze, rhs: Freeze) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    nonisolated func animate<V: VectorArithmetic>(value: V, time: TimeInterval,
                                                 context: inout AnimationContext<V>) -> V? {
        dial.asked = true
        guard let fraction = dial.fraction else { return nil }
        var part = value
        part.scale(by: fraction)
        return part
    }
}

private struct Badge: View {
    let journal: Journal
    let value: Int
    var body: some View {
        HStack(spacing: 0) {
            Color.green.frame(width: 30, height: 30)
            if value % 2 == 1 {
                Text("badge")
                    .onAppear { journal.note("onAppear") }
                    .onDisappear { journal.note("onDisappear") }
                    .task { await waiting(journal, "plain") }
                    .task(id: "badge") { await waiting(journal, "keyed") }
                    .transition(.move(edge: .bottom))
            }
        }
    }
}

/// A view with two tasks brought back while a move removes it.
@MainActor
func probe_SwiftUI_ViewTask_brought_back_before_move_ends(_ r: Recorder) {
    let journal = Journal(), driver = Driver()
    let root = Stage(driver, start: 1) { value in
        Badge(journal: journal, value: value.wrappedValue)
    }
    mounted(driver, root, animations: true) { window in
        step(r, "mounted", journal, window, sorted: true)
        let going = Dial(), coming = Dial()
        going.fraction = 0.25
        coming.fraction = 0.25
        step(r, "removing", journal, window, sorted: true) {
            withAnimation(Animation(Freeze(id: 5, dial: going))) { driver.set(2) }
        }
        step(r, "broughtBack", journal, window, sorted: true) {
            withAnimation(Animation(Freeze(id: 6, dial: coming))) { driver.set(3) }
        }
        step(r, "ended", journal, window, sorted: true) {
            going.fraction = nil
            coming.fraction = nil
        }
        r.record("askedGoing", going.asked)
        r.record("askedComing", coming.asked)
    }
}
