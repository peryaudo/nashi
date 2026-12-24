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
        journal.note(key, context.date, "\(context.cadence) \(context.cadence <= .seconds)")
    }
}

/// The deprecated initializer, whose context has the schedule's own type.
private func typedTimeline<S: TimelineSchedule>(_ schedule: S, _ journal: Journal, _ key: String) -> TimelineView<S, Color> {
    TimelineView(schedule) { (context: TimelineView<S, Color>.Context) in
        journal.note(key, context.date, "\(context.cadence) \(context.cadence <= .seconds)")
    }
}

@MainActor
func probe_SwiftUI_TimelineView_cadence_of_animation_schedules(_ r: Recorder) {
    warmUp()
    let journal = Journal()
    let now = Date()
    let (window, _) = mount(VStack {
        timeline(.animation, journal, "default")
        timeline(.animation(minimumInterval: 0.5), journal, "half")
        timeline(.animation(minimumInterval: 1), journal, "one")
        timeline(.animation(minimumInterval: 60), journal, "sixty")
        timeline(.animation(paused: true), journal, "paused")
        typedTimeline(.animation, journal, "typed context")
    })
    defer { unmount(window) }
    ProbeRunLoop.run(for: 0.35)
    for key in ["default", "half", "one", "sixty", "paused", "typed context"] {
        r.record(key, journal.cadences(key))
    }
    let dates = journal.dates("default")
    r.record("default advances often", dates.count >= 10)
    r.record("default dates ascend", zip(dates, dates.dropFirst()).allSatisfy { $0 < $1 })
}
