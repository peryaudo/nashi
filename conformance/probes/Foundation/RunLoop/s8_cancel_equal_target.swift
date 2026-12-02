// SPDX-License-Identifier: Apache-2.0
// S8: a message scheduled for the target T and cancelled with U, a distinct object that isEqual(_:)
// calls equal to T with the same hash: whether it is still sent.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var calls = 0
}

private final class Target: NSObject {
    let log: Log
    init(log: Log) { self.log = log }
    @objc func take(_ argument: Any?) { log.calls += 1 }
    override func isEqual(_ object: Any?) -> Bool { object is Target }
    override var hash: Int { 7 }
}

func probe_Foundation_RunLoop_s8_cancel_equal_target(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s8_cancel_equal_target.A")
    let log = Log()
    let t = Target(log: log)
    let u = Target(log: log)
    r.record("distinct_but_equal", t !== u && t.isEqual(u))
    RunLoop.current.perform(#selector(Target.take(_:)), target: t, argument: nil, order: 0, modes: [mode])
    RunLoop.current.cancelPerform(#selector(Target.take(_:)), target: u, argument: nil)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.1)
    while log.calls == 0 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("calls", log.calls)
    RunLoop.current.cancelPerformSelectors(withTarget: t)
    keep.invalidate()
}
