// SPDX-License-Identifier: Apache-2.0
// V6: a due timer scheduled in a mode and invalidated before any run never fires.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var calls = 0
}

func probe_Foundation_RunLoop_v6_invalidate_due_never_fires(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.v6_invalidate_due_never_fires.A")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in log.calls += 1 }
    RunLoop.current.add(timer, forMode: mode)
    timer.invalidate()
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.1)
    while Date() < end {
        _ = RunLoop.current.run(mode: mode, before: end)
    }
    r.record("calls", log.calls)
    keep.invalidate()
}
