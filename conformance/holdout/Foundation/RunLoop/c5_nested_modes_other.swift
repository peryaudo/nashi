// SPDX-License-Identifier: Apache-2.0
// C5 with other inputs: the method of a timer in mode P runs mode Q, in which a block queued with
// perform(inModes:block:) runs; the mode the block sees and the mode the method sees after.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var seen: [String] = []
}

private final class Target: NSObject {
    let log: Log
    let inner: RunLoop.Mode
    init(log: Log, inner: RunLoop.Mode) {
        self.log = log
        self.inner = inner
    }
    @objc func fired(_ timer: Timer) {
        let log = self.log
        log.seen.append("outer:" + (RunLoop.current.currentMode?.rawValue ?? "nil"))
        RunLoop.current.perform(inModes: [inner]) {
            log.seen.append("inner:" + (RunLoop.current.currentMode?.rawValue ?? "nil"))
        }
        let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_900_000_000), interval: 0, repeats: false) { _ in }
        RunLoop.current.add(keep, forMode: inner)
        let end = Date().addingTimeInterval(0.3)
        while log.seen.count < 2 && Date() < end {
            _ = RunLoop.current.run(mode: inner, before: min(end, Date().addingTimeInterval(0.02)))
        }
        keep.invalidate()
        log.seen.append("outer_after:" + (RunLoop.current.currentMode?.rawValue ?? "nil"))
    }
}

func probe_Foundation_RunLoop_c5_nested_modes_other(_ r: Recorder) {
    let p = RunLoop.Mode("probe.RunLoop.c5_nested_modes_other.P")
    let q = RunLoop.Mode("probe.RunLoop.c5_nested_modes_other.Q")
    let log = Log()
    let target = Target(log: log, inner: q)
    let timer = Timer(fireAt: Date(timeIntervalSinceReferenceDate: 300), interval: 0, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_900_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(timer, forMode: p)
    RunLoop.current.add(keep, forMode: p)
    let end = Date().addingTimeInterval(0.6)
    while log.seen.count < 3 && Date() < end {
        _ = RunLoop.current.run(mode: p, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("seen", log.seen)
    timer.invalidate()
    keep.invalidate()
}
