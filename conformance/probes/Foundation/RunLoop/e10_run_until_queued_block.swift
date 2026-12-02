// SPDX-License-Identifier: Apache-2.0
// E10: a block queued with perform(_:) runs during run(until:) with a limit 0.05 seconds ahead.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var ran = 0
}

func probe_Foundation_RunLoop_e10_run_until_queued_block(_ r: Recorder) {
    let log = Log()
    RunLoop.current.perform { log.ran += 1 }
    RunLoop.current.run(until: Date().addingTimeInterval(0.05))
    r.record("ran", log.ran)
}
