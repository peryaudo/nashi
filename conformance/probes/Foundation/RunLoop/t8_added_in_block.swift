// SPDX-License-Identifier: Apache-2.0
// T8: a timer whose block adds a second timer, due at once, to the mode that is running: whether
// the second fires before that run returns, and the log.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var items: [String] = []
    var fired = 0
    var second: Timer?
}

func probe_Foundation_RunLoop_t8_added_in_block(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.t8_added_in_block.A")
    let log = Log()
    let first = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in
        log.items.append("first")
        log.fired += 1
        let second = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in
            log.items.append("second")
            log.fired += 1
        }
        log.second = second
        RunLoop.current.add(second, forMode: mode)
    }
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(first, forMode: mode)
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    var calls = 0
    while log.fired < 2 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: end)
        calls += 1
        log.items.append("returned")
    }
    r.record("log", log.items)
    r.record("calls", calls)
    log.second?.invalidate()
    first.invalidate()
    keep.invalidate()
}
