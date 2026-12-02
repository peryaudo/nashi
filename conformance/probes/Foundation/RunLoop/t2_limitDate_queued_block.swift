// SPDX-License-Identifier: Apache-2.0
// T2: limitDate(forMode:) for a mode that holds only a block queued with perform(inModes:block:):
// nil or not, the distant future or not, and whether the block ran.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var ran = 0
    var enabled = true
}

func probe_Foundation_RunLoop_t2_limitDate_queued_block(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.t2_limitDate_queued_block.A")
    let log = Log()
    RunLoop.current.perform(inModes: [mode]) { if log.enabled { log.ran += 1 } }
    let limit = RunLoop.current.limitDate(forMode: mode)
    r.record("is_nil", limit == nil)
    r.record("is_distant_future", limit == Date.distantFuture)
    r.record("ran", log.ran)
    log.enabled = false
}
