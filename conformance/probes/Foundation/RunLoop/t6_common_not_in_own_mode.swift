// SPDX-License-Identifier: Apache-2.0
// T6: a due timer added under RunLoop.Mode.common does not fire in a run of a mode of the probe's
// own, which is in no common set.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

func probe_Foundation_RunLoop_t6_common_not_in_own_mode(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.t6_common_not_in_own_mode.A")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in log.fired += 1 }
    RunLoop.current.add(timer, forMode: .common)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.05)
    while Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("fired", log.fired)
    timer.invalidate()
    keep.invalidate()
}
