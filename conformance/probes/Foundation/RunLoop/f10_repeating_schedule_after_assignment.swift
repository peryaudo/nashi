// SPDX-License-Identifier: Apache-2.0
// F10: the next date after assigning an off-schedule overdue date.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

private func isOnSchedule(_ next: Date, from date: Date, interval: TimeInterval) -> Bool {
    let elapsed = next.timeIntervalSince(date)
    let steps = (elapsed / interval).rounded()
    return steps >= 1 && abs(elapsed - steps * interval) < 0.01
}

private func isOneIntervalAfter(_ next: Date, from start: Date, through end: Date, interval: TimeInterval) -> Bool {
    next.timeIntervalSince(start) >= interval - 0.01 &&
        next.timeIntervalSince(end) <= interval + 0.01
}

func probe_Foundation_RunLoop_f10_repeating_schedule_after_assignment(_ r: Recorder) {
    let loop = RunLoop.current
    let mode = RunLoop.Mode("probe.RunLoop.f10_repeating_schedule_after_assignment.A")
    let log = Log()
    let interval: TimeInterval = 1000
    let creating = Date()
    let original = creating.addingTimeInterval(-2 * interval - 40)
    let timer = Timer(fire: original, interval: interval, repeats: true) { _ in log.fired += 1 }
    let created = Date()
    defer { timer.invalidate() }
    loop.add(timer, forMode: mode)

    let firstLimit = Date().addingTimeInterval(0.25)
    while log.fired == 0 && Date() < firstLimit {
        _ = loop.run(mode: mode, before: min(firstLimit, Date().addingTimeInterval(0.02)))
    }

    // Separate the creation and assignment windows while the next firing is far away.
    let separation = Date().addingTimeInterval(0.08)
    _ = loop.run(mode: mode, before: separation)
    let assigned = creating.addingTimeInterval(-interval + 30)
    let setting = Date()
    timer.fireDate = assigned
    let set = Date()

    let secondLimit = Date().addingTimeInterval(0.25)
    while log.fired < 2 && Date() < secondLimit {
        _ = loop.run(mode: mode, before: min(secondLimit, Date().addingTimeInterval(0.02)))
    }
    let next = timer.fireDate
    r.record("fired", log.fired)
    r.record("on_original_schedule", isOnSchedule(next, from: original, interval: interval))
    r.record("on_assigned_schedule", isOnSchedule(next, from: assigned, interval: interval))
    r.record("one_interval_after_creation", isOneIntervalAfter(next, from: creating, through: created, interval: interval))
    r.record("one_interval_after_assignment", isOneIntervalAfter(next, from: setting, through: set, interval: interval))
}
