// SPDX-License-Identifier: Apache-2.0
// S8: a message scheduled with the argument A and cancelled with B, a distinct object that
// isEqual(_:) calls equal to A with the same hash: whether it is still sent.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls = 0
    @objc func take(_ argument: Any?) { calls += 1 }
}

private final class Same: NSObject {
    override func isEqual(_ object: Any?) -> Bool { object is Same }
    override var hash: Int { 7 }
}

func probe_Foundation_RunLoop_s8_cancel_equal_argument(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s8_cancel_equal_argument.A")
    let target = Target()
    let a = Same()
    let b = Same()
    r.record("distinct_but_equal", a !== b && a.isEqual(b))
    RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: a, order: 0, modes: [mode])
    RunLoop.current.cancelPerform(#selector(Target.take(_:)), target: target, argument: b)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.1)
    while target.calls == 0 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("calls", target.calls)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
    keep.invalidate()
}
