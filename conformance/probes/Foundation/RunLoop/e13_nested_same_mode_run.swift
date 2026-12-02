// SPDX-License-Identifier: Apache-2.0
// E13: a run started in the block of a timer, in the mode the timer fired in, which holds a second
// timer due at once: the inner result, the order of entries and exits, and that the outer call
// returned.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var items: [String] = []
    var inner: Timer?
}

func probe_Foundation_RunLoop_e13_nested_same_mode_run(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e13_nested_same_mode_run.A")
    let log = Log()
    let outer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in
        log.items.append("outer-begin")
        let inner = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in
            log.items.append("inner")
        }
        log.inner = inner
        RunLoop.current.add(inner, forMode: mode)
        let result = RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.05))
        log.items.append("inner-result:\(result)")
        log.items.append("outer-end")
    }
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(outer, forMode: mode)
    RunLoop.current.add(keep, forMode: mode)
    _ = RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.2))
    log.items.append("outer-returned")
    r.record("log", log.items)
    log.inner?.invalidate()
    outer.invalidate()
    keep.invalidate()
}
