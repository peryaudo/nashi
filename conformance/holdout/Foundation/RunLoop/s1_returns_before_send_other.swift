// SPDX-License-Identifier: Apache-2.0
// S1 with other inputs: a message scheduled with the order 3 and an argument of the probe's own
// class has not been sent when the call returns; a run sends it once with that argument, and a
// later run does not send it again.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var received: [AnyObject?] = []
    @objc func take(_ argument: Any?) { received.append(argument as AnyObject?) }
}

private final class Argument: NSObject {}

private func spin(_ mode: RunLoop.Mode, seconds: TimeInterval, until done: () -> Bool) {
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_900_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(seconds)
    while !done() && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    keep.invalidate()
}

func probe_Foundation_RunLoop_s1_returns_before_send_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s1_returns_before_send_other.Z")
    let target = Target()
    let argument = Argument()
    RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: argument, order: 3, modes: [mode])
    r.record("calls_after_perform", target.received.count)
    spin(mode, seconds: 0.3) { !target.received.isEmpty }
    r.record("calls_after_run", target.received.count)
    r.record("argument_identical", target.received.first.map { $0 === argument } ?? false)
    spin(mode, seconds: 0.08) { false }
    r.record("calls_after_second_run", target.received.count)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
}
