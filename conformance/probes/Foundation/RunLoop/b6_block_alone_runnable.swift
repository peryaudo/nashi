// SPDX-License-Identifier: Apache-2.0
// B6: whether a queued block alone makes a mode runnable: a mode of the probe's own that holds
// nothing, one block queued for it, run with a limit 0.05 seconds ahead.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var calls = 0
    var enabled = true
}

func probe_Foundation_RunLoop_b6_block_alone_runnable(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.b6_block_alone_runnable.A")
    let log = Log()
    RunLoop.current.perform(inModes: [mode]) { if log.enabled { log.calls += 1 } }
    r.record("result", RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.05)))
    r.record("calls", log.calls)
    log.enabled = false
}
