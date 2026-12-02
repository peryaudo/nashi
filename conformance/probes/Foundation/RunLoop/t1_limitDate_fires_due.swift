// SPDX-License-Identifier: Apache-2.0
// T1: whether the pass limitDate(forMode:) makes fires a timer that is due: the calls of its block
// after one call of limitDate(forMode:) and after a second.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

func probe_Foundation_RunLoop_t1_limitDate_fires_due(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.t1_limitDate_fires_due.A")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in log.fired += 1 }
    RunLoop.current.add(timer, forMode: mode)
    _ = RunLoop.current.limitDate(forMode: mode)
    r.record("after_first", log.fired)
    _ = RunLoop.current.limitDate(forMode: mode)
    r.record("after_second", log.fired)
    timer.invalidate()
}
