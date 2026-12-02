// SPDX-License-Identifier: Apache-2.0
// C5: currentMode in nested runs. The block of a timer in mode A runs mode B, in which a second
// timer fires; the inner block's mode and the outer block's mode after the inner run returned.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var seen: [String] = []
    var outerDone = false
}

func probe_Foundation_RunLoop_c5_nested_modes(_ r: Recorder) {
    let a = RunLoop.Mode("probe.RunLoop.c5_nested_modes.A")
    let b = RunLoop.Mode("probe.RunLoop.c5_nested_modes.B")
    let log = Log()
    let past = Date(timeIntervalSinceReferenceDate: 0)
    let far = Date(timeIntervalSinceReferenceDate: 4_000_000_000)
    let inner = Timer(fire: past, interval: 0, repeats: false) { _ in
        log.seen.append("inner:" + (RunLoop.current.currentMode?.rawValue ?? "nil"))
    }
    let keepB = Timer(fire: far, interval: 0, repeats: false) { _ in }
    RunLoop.current.add(inner, forMode: b)
    RunLoop.current.add(keepB, forMode: b)
    let outer = Timer(fire: past, interval: 0, repeats: false) { _ in
        log.seen.append("outer:" + (RunLoop.current.currentMode?.rawValue ?? "nil"))
        let end = Date().addingTimeInterval(0.3)
        while log.seen.count < 2 && Date() < end {
            _ = RunLoop.current.run(mode: b, before: min(end, Date().addingTimeInterval(0.02)))
        }
        log.seen.append("outer_after:" + (RunLoop.current.currentMode?.rawValue ?? "nil"))
        log.outerDone = true
    }
    let keepA = Timer(fire: far, interval: 0, repeats: false) { _ in }
    RunLoop.current.add(outer, forMode: a)
    RunLoop.current.add(keepA, forMode: a)
    let end = Date().addingTimeInterval(0.6)
    while !log.outerDone && Date() < end {
        _ = RunLoop.current.run(mode: a, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("seen", log.seen)
    for t in [inner, keepB, outer, keepA] { t.invalidate() }
}
