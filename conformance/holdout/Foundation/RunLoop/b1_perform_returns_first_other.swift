// SPDX-License-Identifier: Apache-2.0
// B1 with other inputs: two blocks queued with perform(_:) have not run when the calls return; each
// runs once in a run of the default mode and not again in a later one.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var first = 0
    var second = 0
}

func probe_Foundation_RunLoop_b1_perform_returns_first_other(_ r: Recorder) {
    let log = Log()
    RunLoop.current.perform { log.first += 1 }
    RunLoop.current.perform { log.second += 1 }
    r.record("calls_after_perform", log.first + log.second)
    ProbeRunLoop.run(until: { log.first > 0 && log.second > 0 }, timeout: 0.3)
    r.record("calls_after_run", [log.first, log.second])
    ProbeRunLoop.run(for: 0.08)
    r.record("calls_after_second_run", [log.first, log.second])
}
