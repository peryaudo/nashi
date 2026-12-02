// SPDX-License-Identifier: Apache-2.0
// V2: fire() on a repeating timer scheduled in a mode, made with a far-future constant date, leaves
// fireDate as it was.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_v2_fire_keeps_schedule_scheduled(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.v2_fire_keeps_schedule_scheduled.A")
    let date = Date(timeIntervalSinceReferenceDate: 4_000_000_000)
    let timer = Timer(fire: date, interval: 5, repeats: true) { _ in }
    RunLoop.current.add(timer, forMode: mode)
    let before = timer.fireDate
    timer.fire()
    r.record("unchanged", timer.fireDate == before)
    r.record("equals_made_with", timer.fireDate == date)
    timer.invalidate()
}
