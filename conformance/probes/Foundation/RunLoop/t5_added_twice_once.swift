// SPDX-License-Identifier: Apache-2.0
// T5: a due nonrepeating timer added twice to one mode fires once.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

func probe_Foundation_RunLoop_t5_added_twice_once(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.t5_added_twice_once.A")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in log.fired += 1 }
    RunLoop.current.add(timer, forMode: mode)
    RunLoop.current.add(timer, forMode: mode)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.1)
    while Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("fired", log.fired)
    timer.invalidate()
    keep.invalidate()
}
