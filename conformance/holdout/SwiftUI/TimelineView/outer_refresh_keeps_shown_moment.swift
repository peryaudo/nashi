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
    let start: Date
    @State private var value = 0
    var body: some View {
        journal.write = { value = $0 }
        return TimelineView(.periodic(from: start, by: 20)) { context in
            VStack {
                journal.note("a", context.date, "\(context.cadence)")
                Text("\(value)")
            }
        }
    }
}

@MainActor
func probe_SwiftUI_TimelineView_outer_refresh_keeps_shown_moment(_ r: Recorder) {
    warmUp()
    let journal = Journal()
    let now = Date()
    let (window, _) = mount(Root(journal: journal, start: now.addingTimeInterval(-10.5 * 20)))
    defer { unmount(window) }
    ProbeRunLoop.run(for: 0.2)
    let before = journal.all().count
    let shown = journal.dates().last
    journal.write?(5)
    ProbeRunLoop.run(for: 0.2)
    let after = journal.all().dropFirst(before)
    r.record("content ran again", !after.isEmpty)
    r.record("same moment", after.allSatisfy { $0.date == shown })
    r.record("cadences", journal.cadences("a"))
}
