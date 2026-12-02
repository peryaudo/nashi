// SPDX-License-Identifier: Apache-2.0
// F9 with other inputs: a repeating timer with the first date 100 and the interval 700, after it
// fired: no further firing in 0.1 seconds more of running, and fireDate in the future, at most 700
// seconds ahead, and on the schedule ((fireDate - 100) a whole multiple of 700).
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

func probe_Foundation_RunLoop_f9_repeating_schedule_kept_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.f9_repeating_schedule_kept_other.Z")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 100), interval: 700, repeats: true) { _ in log.fired += 1 }
    RunLoop.current.add(timer, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while log.fired == 0 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    let more = Date().addingTimeInterval(0.1)
    while Date() < more {
        _ = RunLoop.current.run(mode: mode, before: more)
    }
    let now = Date()
    let next = timer.fireDate
    let remainder = (next.timeIntervalSinceReferenceDate - 100).truncatingRemainder(dividingBy: 700)
    r.record("fired", log.fired)
    r.record("later_than_now", next > now)
    r.record("at_most_one_interval_ahead", next.timeIntervalSince(now) <= 700)
    r.record("remainder", (remainder * 1000).rounded() / 1000)
    timer.invalidate()
}
