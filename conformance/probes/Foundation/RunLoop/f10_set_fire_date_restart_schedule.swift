// SPDX-License-Identifier: Apache-2.0
// F10: the repeating timer of F9 (first date 0, interval 1000), after its first firing, its
// fireDate set to the past constant 500.25: after the next firing, whether the schedule restarts at
// the date set (fireDate - 500.25 a multiple of 1000) or stays (fireDate a multiple of 1000).
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

private func rounded(_ value: Double) -> Double { (value * 1000).rounded() / 1000 }

func probe_Foundation_RunLoop_f10_set_fire_date_restart_schedule(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.f10_set_fire_date_restart_schedule.A")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 1000, repeats: true) { _ in log.fired += 1 }
    RunLoop.current.add(timer, forMode: mode)
    let end = Date().addingTimeInterval(0.4)
    while log.fired == 0 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    let set = 500.25
    timer.fireDate = Date(timeIntervalSinceReferenceDate: set)
    while log.fired < 2 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    let next = timer.fireDate.timeIntervalSinceReferenceDate
    r.record("fired", log.fired)
    r.record("remainder_from_set_date", rounded((next - set).truncatingRemainder(dividingBy: 1000)))
    r.record("remainder_from_first_date", rounded(next.truncatingRemainder(dividingBy: 1000)))
    timer.invalidate()
}
