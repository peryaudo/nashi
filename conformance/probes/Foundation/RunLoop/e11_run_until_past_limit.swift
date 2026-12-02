// SPDX-License-Identifier: Apache-2.0
// E11: run(until:) with a limit that has passed returns; whether a block queued with perform(_:)
// before the call ran during it.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var ran = 0
    var enabled = true
}

func probe_Foundation_RunLoop_e11_run_until_past_limit(_ r: Recorder) {
    let log = Log()
    RunLoop.current.perform { if log.enabled { log.ran += 1 } }
    RunLoop.current.run(until: Date.distantPast)
    r.record("returned", true)
    r.record("ran", log.ran)
    log.enabled = false
}
