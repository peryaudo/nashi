// SPDX-License-Identifier: Apache-2.0
// V6 with other inputs: a repeating timer with the interval 0.005 that invalidates itself in its
// block at the fifth call has been called five times after 0.1 seconds more of running.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var calls = 0
}

func probe_Foundation_RunLoop_v6_invalidate_in_block_third_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.v6_invalidate_in_block_third_other.Z")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 30), interval: 0.005, repeats: true) { t in
        log.calls += 1
        if log.calls == 5 { t.invalidate() }
    }
    RunLoop.current.add(timer, forMode: mode)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_900_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.4)
    while log.calls < 5 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    let more = Date().addingTimeInterval(0.1)
    while Date() < more {
        _ = RunLoop.current.run(mode: mode, before: more)
    }
    r.record("calls", log.calls)
    r.record("isValid", timer.isValid)
    timer.invalidate()
    keep.invalidate()
}
