// SPDX-License-Identifier: Apache-2.0
// B5: a block queued with perform(inModes: []): whether it runs in a run of the default mode or of
// a mode of the probe's own.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var calls = 0
    var enabled = true
}

func probe_Foundation_RunLoop_b5_inModes_empty(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.b5_inModes_empty.A")
    let log = Log()
    RunLoop.current.perform(inModes: []) { if log.enabled { log.calls += 1 } }
    r.record("queued", true)
    ProbeRunLoop.run(for: 0.05)
    r.record("after_default_mode", log.calls)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.05)
    while Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    keep.invalidate()
    r.record("after_own_mode", log.calls)
    log.enabled = false
}
