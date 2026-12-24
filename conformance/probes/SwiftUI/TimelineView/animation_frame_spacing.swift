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

private func gaps(_ dates: [Date]) -> [Double] {
    zip(dates, dates.dropFirst()).map { $1.timeIntervalSince($0) }
}

/// Built outside the main actor: the content closure must not be isolated to it, since SwiftUI may
/// call it from another thread.
private func timeline<S: TimelineSchedule>(_ schedule: S, _ journal: Journal, _ key: String) -> TimelineView<S, Color> {
    TimelineView(schedule) { (context: TimelineViewDefaultContext) in
        journal.note(key, context.date, "\(context.cadence)")
    }
}

@MainActor
func probe_SwiftUI_TimelineView_animation_frame_spacing(_ r: Recorder) {
    warmUp()
    let journal = Journal()
    let now = Date()
    let (window, _) = mount(timeline(.animation, journal, "a"))
    defer { unmount(window) }
    _ = ProbeRunLoop.run(until: { journal.dates().count >= 12 }, timeout: 0.6)
    let dates = Array(journal.dates().dropFirst(2).prefix(9))
    let spacing = gaps(dates).sorted()
    r.record("enough", dates.count == 9)
    r.record("median spacing", spacing.isEmpty ? nil : (spacing[spacing.count / 2] * 100).rounded() / 100)
    r.record("all exactly a sixtieth", spacing.allSatisfy { abs($0 - 1.0 / 60) < 0.00001 })
    r.record("all exactly a hundred twentieth", spacing.allSatisfy { abs($0 - 1.0 / 120) < 0.00001 })
    r.record("first date is current", journal.dates().first.map { abs($0.timeIntervalSince(now)) < 0.3 })
}
