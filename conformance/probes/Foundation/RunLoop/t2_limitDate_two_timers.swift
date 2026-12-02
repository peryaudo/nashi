// SPDX-License-Identifier: Apache-2.0
// T2: limitDate(forMode:) for a mode with two timers at far-future constants F1 < F2, added in one
// order to one mode and in the other order to another.
import Foundation
import ProbeKit

private func seconds(_ date: Date?) -> Double { date?.timeIntervalSinceReferenceDate ?? -1 }

func probe_Foundation_RunLoop_t2_limitDate_two_timers(_ r: Recorder) {
    let a = RunLoop.Mode("probe.RunLoop.t2_limitDate_two_timers.A")
    let b = RunLoop.Mode("probe.RunLoop.t2_limitDate_two_timers.B")
    let f1 = Date(timeIntervalSinceReferenceDate: 3_000_000_000)
    let f2 = Date(timeIntervalSinceReferenceDate: 4_000_000_000)
    let timers = [f1, f2, f2, f1].map { Timer(fire: $0, interval: 0, repeats: false) { _ in } }
    RunLoop.current.add(timers[0], forMode: a)
    RunLoop.current.add(timers[1], forMode: a)
    RunLoop.current.add(timers[2], forMode: b)
    RunLoop.current.add(timers[3], forMode: b)
    r.record("earlier_added_first", seconds(RunLoop.current.limitDate(forMode: a)))
    r.record("earlier_added_second", seconds(RunLoop.current.limitDate(forMode: b)))
    for t in timers { t.invalidate() }
}
