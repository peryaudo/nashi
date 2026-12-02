// SPDX-License-Identifier: Apache-2.0
// E10: run(until:) runs the default mode: a timer made with scheduledTimer that is due fires during
// a call with a limit 0.05 seconds ahead, and a due timer in a mode of the probe's own does not.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var scheduled = 0
    var own = 0
}

func probe_Foundation_RunLoop_e10_run_until_scheduled_timer(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e10_run_until_scheduled_timer.A")
    let log = Log()
    let scheduled = Timer.scheduledTimer(withTimeInterval: 0, repeats: false) { _ in log.scheduled += 1 }
    let own = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in log.own += 1 }
    RunLoop.current.add(own, forMode: mode)
    RunLoop.current.run(until: Date().addingTimeInterval(0.05))
    r.record("scheduled_fired", log.scheduled)
    r.record("own_mode_fired", log.own)
    scheduled.invalidate()
    own.invalidate()
}
