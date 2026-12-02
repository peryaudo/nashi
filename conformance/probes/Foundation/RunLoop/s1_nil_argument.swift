// SPDX-License-Identifier: Apache-2.0
// S1: a message scheduled with the argument nil is sent with nil.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var received: [Bool] = []
    @objc func take(_ argument: Any?) { received.append(argument == nil) }
}

func probe_Foundation_RunLoop_s1_nil_argument(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s1_nil_argument.A")
    let target = Target()
    RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: nil, order: 0, modes: [mode])
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while target.received.isEmpty && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("received_nil", target.received)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
    keep.invalidate()
}
