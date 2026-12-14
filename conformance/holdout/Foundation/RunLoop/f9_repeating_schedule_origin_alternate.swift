// SPDX-License-Identifier: Apache-2.0
// F9: the next date after a repeating timer fires from an overdue first date.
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

func probe_Foundation_RunLoop_f9_repeating_schedule_origin_alternate(_ r: Recorder) {
    let loop = RunLoop.current
    let mode = RunLoop.Mode("probe.RunLoop.f9_repeating_schedule_origin_alternate.A")
    let log = Log()
    let interval: TimeInterval = 360
    let creating = Date()
    let original = creating.addingTimeInterval(-2 * interval - 25)
    let timer = Timer(fire: original, interval: interval, repeats: true) { _ in log.fired += 1 }
    let created = Date()
    defer { timer.invalidate() }
    loop.add(timer, forMode: mode)

    let firstLimit = Date().addingTimeInterval(0.25)
    while log.fired == 0 && Date() < firstLimit {
        _ = loop.run(mode: mode, before: min(firstLimit, Date().addingTimeInterval(0.02)))
    }

    let followUp = Date().addingTimeInterval(0.08)
    _ = loop.run(mode: mode, before: followUp)
    let next = timer.fireDate
    r.record("fired", log.fired)
    let afterRun = Date()
    r.record("next_is_future", next > afterRun)
    r.record("within_one_interval", next.timeIntervalSince(afterRun) <= interval + 0.01)
    r.record("on_original_schedule", isOnSchedule(next, from: original, interval: interval))
    r.record("one_interval_after_creation", isOneIntervalAfter(next, from: creating, through: created, interval: interval))
}
