// SPDX-License-Identifier: Apache-2.0
// T2 with other inputs: limitDate(forMode:) for a mode with three timers at far-future constants,
// the earliest added second.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_t2_limitDate_two_timers_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.t2_limitDate_two_timers_other.Z")
    let dates = [3_800_000_000.0, 3_100_000_000.0, 3_400_000_000.0]
    let timers = dates.map { Timer(fire: Date(timeIntervalSinceReferenceDate: $0), interval: 0, repeats: false) { _ in } }
    for t in timers { RunLoop.current.add(t, forMode: mode) }
    r.record("seconds", RunLoop.current.limitDate(forMode: mode)?.timeIntervalSinceReferenceDate ?? -1)
    for t in timers { t.invalidate() }
}
