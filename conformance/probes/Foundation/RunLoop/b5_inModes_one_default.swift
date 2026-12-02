// SPDX-License-Identifier: Apache-2.0
// B5: the nearest input to perform(inModes: []) that has an element: a block queued with
// perform(inModes: [.default]) runs once in a run of the default mode.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var calls = 0
    var enabled = true
}

func probe_Foundation_RunLoop_b5_inModes_one_default(_ r: Recorder) {
    let log = Log()
    RunLoop.current.perform(inModes: [.default]) { if log.enabled { log.calls += 1 } }
    r.record("before_run", log.calls)
    ProbeRunLoop.run(for: 0.05)
    r.record("after_default_mode", log.calls)
    ProbeRunLoop.run(for: 0.05)
    r.record("after_second_run", log.calls)
    log.enabled = false
}
