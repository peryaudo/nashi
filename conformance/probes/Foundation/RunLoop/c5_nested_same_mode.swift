// SPDX-License-Identifier: Apache-2.0
// C5: currentMode in nested runs of one mode. The block of a timer in mode A adds a second timer,
// due at once, to A and runs A again; the inner block's mode and the outer block's mode after the
// inner run returned.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var seen: [String] = []
    var outerDone = false
    var inner: Timer?
}

func probe_Foundation_RunLoop_c5_nested_same_mode(_ r: Recorder) {
    let a = RunLoop.Mode("probe.RunLoop.c5_nested_same_mode.A")
    let log = Log()
    let outer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in
        log.seen.append("outer:" + (RunLoop.current.currentMode?.rawValue ?? "nil"))
        let inner = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in
            log.seen.append("inner:" + (RunLoop.current.currentMode?.rawValue ?? "nil"))
        }
        log.inner = inner
        RunLoop.current.add(inner, forMode: a)
        let end = Date().addingTimeInterval(0.3)
        while log.seen.count < 2 && Date() < end {
            _ = RunLoop.current.run(mode: a, before: min(end, Date().addingTimeInterval(0.02)))
        }
        log.seen.append("outer_after:" + (RunLoop.current.currentMode?.rawValue ?? "nil"))
        log.outerDone = true
    }
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(outer, forMode: a)
    RunLoop.current.add(keep, forMode: a)
    let end = Date().addingTimeInterval(0.6)
    while !log.outerDone && Date() < end {
        _ = RunLoop.current.run(mode: a, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("seen", log.seen)
    log.inner?.invalidate()
    outer.invalidate()
    keep.invalidate()
}
