// SPDX-License-Identifier: Apache-2.0
// F5: nonrepeating timers made with the intervals 0 and -1 fire once added to a mode that is run.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var zero = 0
    var negative = 0
}

func probe_Foundation_RunLoop_f5_nonpositive_interval_fires(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.f5_nonpositive_interval_fires.A")
    let log = Log()
    let zero = Timer(timeInterval: 0, repeats: false) { _ in log.zero += 1 }
    let negative = Timer(timeInterval: -1, repeats: false) { _ in log.negative += 1 }
    RunLoop.current.add(zero, forMode: mode)
    RunLoop.current.add(negative, forMode: mode)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while (log.zero == 0 || log.negative == 0) && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("zero_fired", log.zero)
    r.record("negative_fired", log.negative)
    for t in [zero, negative, keep] { t.invalidate() }
}
