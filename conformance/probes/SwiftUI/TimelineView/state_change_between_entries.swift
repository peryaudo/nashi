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

/// The offset from `base` in seconds when the date is one of the scheduled ones, else whether it is
/// the time of the probe's own run.
private func tag(_ date: Date, _ base: Date, _ known: [Double]) -> String {
    let offset = date.timeIntervalSince(base)
    for value in known where abs(offset - value) < 0.0001 { return "\(value)" }
    return abs(offset) < 0.3 ? "current" : "other"
}

private struct Root: View {
    let journal: Journal
    let dates: [Date]
    @State private var value = 0
    var body: some View {
        journal.write = { value = $0 }
        return TimelineView(.explicit(dates)) { context in
            VStack {
                journal.note("a", context.date, "\(context.cadence)")
                Text("\(value)")
            }
        }
    }
}

@MainActor
func probe_SwiftUI_TimelineView_state_change_between_entries(_ r: Recorder) {
    warmUp()
    let journal = Journal()
    let now = Date()
    let (window, _) = mount(Root(journal: journal, dates: [now.addingTimeInterval(-5), now.addingTimeInterval(30)]))
    defer { unmount(window) }
    ProbeRunLoop.run(for: 0.2)
    let before = journal.all().count
    journal.write?(1)
    ProbeRunLoop.run(for: 0.2)
    let after = journal.all().dropFirst(before)
    r.record("ran again", !after.isEmpty)
    r.record("dates after write", after.map { tag($0.date, now, [-5, 30]) })
}
