// SPDX-License-Identifier: Apache-2.0
// E10 (margin): run(until:) with a limit 0.3 seconds ahead, during which a scheduled timer that is
// due fires, does not come back before the limit.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

func probe_Foundation_RunLoop_e10_run_until_waits(_ r: Recorder) {
    let log = Log()
    let timer = Timer.scheduledTimer(withTimeInterval: 0, repeats: false) { _ in log.fired += 1 }
    let limit = Date().addingTimeInterval(0.3)
    RunLoop.current.run(until: limit)
    r.record("returned_before_limit", Date() < limit)
    r.record("fired", log.fired)
    timer.invalidate()
}
