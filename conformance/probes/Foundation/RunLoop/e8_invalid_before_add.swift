// SPDX-License-Identifier: Apache-2.0
// E8 (and V7): a timer invalidated before it was added to a mode: the result of a run of that mode
// with a limit 0.05 seconds ahead, and that the timer did not fire.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

func probe_Foundation_RunLoop_e8_invalid_before_add(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e8_invalid_before_add.A")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in log.fired += 1 }
    timer.invalidate()
    RunLoop.current.add(timer, forMode: mode)
    r.record("result", RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.05)))
    r.record("fired", log.fired)
}
