// SPDX-License-Identifier: Apache-2.0
// B1: perform(_:) returns before the block runs; the block runs once in a run of the default mode
// and not again in a later one.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var calls = 0
}

func probe_Foundation_RunLoop_b1_perform_returns_first(_ r: Recorder) {
    let log = Log()
    RunLoop.current.perform { log.calls += 1 }
    r.record("calls_after_perform", log.calls)
    ProbeRunLoop.run(until: { log.calls > 0 }, timeout: 0.3)
    r.record("calls_after_run", log.calls)
    ProbeRunLoop.run(for: 0.05)
    r.record("calls_after_second_run", log.calls)
}
