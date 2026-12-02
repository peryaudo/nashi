// SPDX-License-Identifier: Apache-2.0
// V1: fire() on a repeating timer in no loop: the calls when fire() returns and isValid then; the
// calls after a second and a third fire().
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var calls = 0
}

func probe_Foundation_RunLoop_v1_fire_unscheduled_repeating(_ r: Recorder) {
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 5, repeats: true) { _ in log.calls += 1 }
    timer.fire()
    r.record("calls_after_first", log.calls)
    r.record("isValid_after_first", timer.isValid)
    timer.fire()
    r.record("calls_after_second", log.calls)
    timer.fire()
    r.record("calls_after_third", log.calls)
    timer.invalidate()
}
