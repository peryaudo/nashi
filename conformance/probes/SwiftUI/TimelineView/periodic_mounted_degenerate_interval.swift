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

/// Built outside the main actor: the content closure must not be isolated to it, since SwiftUI may
/// call it from another thread.
private func timeline<S: TimelineSchedule>(_ schedule: S, _ journal: Journal, _ key: String) -> TimelineView<S, Color> {
    TimelineView(schedule) { (context: TimelineViewDefaultContext) in
        journal.note(key, context.date, "\(context.cadence)")
    }
}

@MainActor
func probe_SwiftUI_TimelineView_periodic_mounted_degenerate_interval(_ r: Recorder) {
    warmUp()
    for (key, interval) in [("zero", 0.0), ("negative", -10.0)] {
        let journal = Journal()
        let now = Date()
        let (window, _) = mount(timeline(.periodic(from: now, by: interval), journal, "a"))
        ProbeRunLoop.run(for: 0.3)
        let runs = journal.all()
        unmount(window)
        r.record(key + " runs", runs.count <= 4 ? "\(runs.count)" : "many")
        r.record(key + " dates are numbers", runs.allSatisfy { !$0.date.timeIntervalSinceReferenceDate.isNaN })
    }
}
