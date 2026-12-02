// SPDX-License-Identifier: Apache-2.0
// B2: which modes a block queued with perform(_:) runs in: after a run of a mode of the probe's own,
// and after a run of the default mode.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var calls = 0
}

func probe_Foundation_RunLoop_b2_perform_modes(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.b2_perform_modes.A")
    let log = Log()
    RunLoop.current.perform { log.calls += 1 }
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.05)
    while Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    keep.invalidate()
    r.record("after_own_mode", log.calls)
    ProbeRunLoop.run(until: { log.calls > 0 }, timeout: 0.3)
    r.record("after_default_mode", log.calls)
}
