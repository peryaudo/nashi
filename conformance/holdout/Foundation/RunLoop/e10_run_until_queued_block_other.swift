// SPDX-License-Identifier: Apache-2.0
// E10 with other inputs: two blocks queued with perform(_:) both run during run(until:) with a limit
// 0.08 seconds ahead.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var ran = 0
}

func probe_Foundation_RunLoop_e10_run_until_queued_block_other(_ r: Recorder) {
    let log = Log()
    RunLoop.current.perform { log.ran += 1 }
    RunLoop.current.perform { log.ran += 10 }
    RunLoop.current.run(until: Date().addingTimeInterval(0.08))
    r.record("ran", log.ran)
}
