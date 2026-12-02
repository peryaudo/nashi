// SPDX-License-Identifier: Apache-2.0
// T9: two timers due at once in one mode, each of whose blocks invalidates the other: the total
// count of calls.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var calls = 0
    var x: Timer?
    var y: Timer?
}

func probe_Foundation_RunLoop_t9_mutual_invalidate(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.t9_mutual_invalidate.A")
    let log = Log()
    let date = Date(timeIntervalSinceReferenceDate: 0)
    let x = Timer(fire: date, interval: 0, repeats: false) { _ in
        log.calls += 1
        log.y?.invalidate()
    }
    let y = Timer(fire: date, interval: 0, repeats: false) { _ in
        log.calls += 1
        log.x?.invalidate()
    }
    log.x = x
    log.y = y
    RunLoop.current.add(x, forMode: mode)
    RunLoop.current.add(y, forMode: mode)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.1)
    while Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("calls", log.calls)
    log.x = nil
    log.y = nil
    for t in [x, y, keep] { t.invalidate() }
}
