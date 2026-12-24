// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Run {
    let date: Date
    let cadence: String
    let at: Date
}

private final class Journal: @unchecked Sendable {
    private let lock = ProbeLock()
    private var runs: [String: [Run]] = [:]
    var events: [String] = []
    var frames: [String: CGRect] = [:]
    var write: ((Int) -> Void)?
    func note(_ key: String, _ date: Date, _ cadence: String) -> Color {
        lock.lock()
        runs[key, default: []].append(Run(date: date, cadence: cadence, at: Date()))
        lock.unlock()
        return Color.clear
    }
    func all(_ key: String = "a") -> [Run] {
        lock.lock()
        defer { lock.unlock() }
        return runs[key] ?? []
    }
    func dates(_ key: String = "a") -> [Date] {
        var result: [Date] = []
        for run in all(key) where result.last != run.date { result.append(run.date) }
        return result
    }
    func cadences(_ key: String) -> [String] {
        var result: [String] = []
        for run in all(key) where result.last != run.cadence { result.append(run.cadence) }
        return result
    }
}

@MainActor
private func mount<V: View>(_ root: V) -> (UIWindow, UIHostingController<V>) {
    let host = UIHostingController(rootView: root)
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    return (window, host)
}

@MainActor
private func unmount(_ window: UIWindow) {
    window.isHidden = true
    window.rootViewController = nil
    ProbeRunLoop.turn(3)
}

@MainActor
private func warmUp() {
    let (window, _) = mount(Text("warm"))
    ProbeRunLoop.run(for: 0.05)
    unmount(window)
}

private struct Root: View {
    let journal: Journal
    @State private var value = 0
    var body: some View {
        journal.write = { value = $0 }
        return TimelineView(.animation(minimumInterval: 0.05, paused: value == 1)) { context in
            journal.note("a", context.date, "\(context.cadence)")
        }
    }
}

@MainActor
func probe_SwiftUI_TimelineView_animation_pause_and_resume(_ r: Recorder) {
    warmUp()
    let journal = Journal()
    let (window, _) = mount(Root(journal: journal))
    defer { unmount(window) }
    ProbeRunLoop.run(for: 0.2)
    let last = journal.dates().last
    let paused = Date()
    journal.write?(1)
    ProbeRunLoop.run(for: 0.2)
    let shown = journal.dates().last
    let count = journal.dates().count
    ProbeRunLoop.run(for: 0.2)
    r.record("advanced while paused", journal.dates().count > count)
    r.record("shown date after pause write", shown.map { $0.timeIntervalSince(paused) > 0.02 })
    r.record("pause keeps the date shown before it", shown == last)
    r.record("shown date is later than the pause write", shown.map { $0 > paused })
    let resumed = Date()
    journal.write?(0)
    ProbeRunLoop.run(for: 0.2)
    let later = journal.dates().dropFirst(count)
    r.record("advanced after resume", !later.isEmpty)
    r.record("first resumed date is new", later.first.map { $0 >= resumed.addingTimeInterval(-0.06) })
}
