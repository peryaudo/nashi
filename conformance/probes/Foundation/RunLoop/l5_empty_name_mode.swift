// SPDX-License-Identifier: Apache-2.0
// L5: a mode named by the empty string can hold a timer and be run; a timer of another mode does
// not fire in that run.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var empty = 0
    var other = 0
}

func probe_Foundation_RunLoop_l5_empty_name_mode(_ r: Recorder) {
    let mode = RunLoop.Mode("")
    let otherMode = RunLoop.Mode("probe.RunLoop.l5_empty_name_mode.A")
    let log = Log()
    let past = Date(timeIntervalSinceReferenceDate: 0)
    let timer = Timer(fire: past, interval: 0, repeats: false) { _ in log.empty += 1 }
    let other = Timer(fire: past, interval: 0, repeats: false) { _ in log.other += 1 }
    RunLoop.current.add(timer, forMode: mode)
    RunLoop.current.add(other, forMode: otherMode)
    let end = Date().addingTimeInterval(0.3)
    while log.empty == 0 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("fired", log.empty)
    r.record("other_mode_fired", log.other)
    timer.invalidate()
    other.invalidate()
}
