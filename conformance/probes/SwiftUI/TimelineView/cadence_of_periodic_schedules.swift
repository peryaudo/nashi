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

/// The deprecated initializer, whose context has the schedule's own type.
private func typedTimeline<S: TimelineSchedule>(_ schedule: S, _ journal: Journal, _ key: String) -> TimelineView<S, Color> {
    TimelineView(schedule) { (context: TimelineView<S, Color>.Context) in
        journal.note(key, context.date, "\(context.cadence) \(context.cadence <= .seconds)")
    }
}

@MainActor
func probe_SwiftUI_TimelineView_cadence_of_periodic_schedules(_ r: Recorder) {
    warmUp()
    let journal = Journal()
    let now = Date()
    let (window, _) = mount(VStack {
        TimelineView(.periodic(from: now, by: 0.5)) { context in
            journal.note("half", context.date, "\(context.cadence) \(context.cadence <= .seconds)")
        }
        TimelineView(.periodic(from: now, by: 1)) { context in
            journal.note("one", context.date, "\(context.cadence) \(context.cadence <= .seconds)")
        }
        TimelineView(.periodic(from: now, by: 30)) { context in
            journal.note("thirty", context.date, "\(context.cadence) \(context.cadence <= .seconds)")
        }
        TimelineView(.periodic(from: now, by: 60)) { context in
            journal.note("minute", context.date, "\(context.cadence) \(context.cadence <= .seconds)")
        }
        TimelineView(.periodic(from: now, by: 3600)) { context in
            journal.note("hour", context.date, "\(context.cadence) \(context.cadence <= .seconds)")
        }
        typedTimeline(.periodic(from: now, by: 0.5), journal, "typed context")
    })
    defer { unmount(window) }
    ProbeRunLoop.run(for: 0.35)
    for key in ["half", "one", "thirty", "minute", "hour", "typed context"] {
        r.record(key, journal.cadences(key))
    }
}
