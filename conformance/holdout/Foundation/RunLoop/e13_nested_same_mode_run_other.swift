// SPDX-License-Identifier: Apache-2.0
// E13 with other inputs: a run started in the method of a timer made with a selector, in the mode it
// fired in, which then holds a second timer due at once: the inner result, the order of entries
// and exits, and that the outer call returned.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var items: [String] = []
}

private final class Target: NSObject {
    let log: Log
    let mode: RunLoop.Mode
    var inner: Timer?
    init(log: Log, mode: RunLoop.Mode) {
        self.log = log
        self.mode = mode
    }
    @objc func fired(_ timer: Timer) {
        let log = self.log
        log.items.append("outer-begin")
        let inner = Timer(fire: Date(timeIntervalSinceReferenceDate: 50), interval: 0, repeats: false) { _ in log.items.append("inner") }
        self.inner = inner
        RunLoop.current.add(inner, forMode: mode)
        let result = RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.06))
        log.items.append("inner-result:\(result)")
        log.items.append("outer-end")
    }
}

func probe_Foundation_RunLoop_e13_nested_same_mode_run_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e13_nested_same_mode_run_other.Z")
    let log = Log()
    let target = Target(log: log, mode: mode)
    let outer = Timer(fireAt: Date(timeIntervalSinceReferenceDate: 40), interval: 0, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_900_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(outer, forMode: mode)
    RunLoop.current.add(keep, forMode: mode)
    _ = RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.25))
    log.items.append("outer-returned")
    r.record("log", log.items)
    target.inner?.invalidate()
    outer.invalidate()
    keep.invalidate()
}
