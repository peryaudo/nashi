// SPDX-License-Identifier: Apache-2.0
// S3: two messages of the same order scheduled one after the other: the order they are sent in.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var received: [String] = []
    @objc func take(_ argument: Any?) { received.append(argument as? String ?? "?") }
}

func probe_Foundation_RunLoop_s3_same_order(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s3_same_order.A")
    let target = Target()
    RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: "first", order: 5, modes: [mode])
    RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: "second", order: 5, modes: [mode])
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while target.received.count < 2 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("sent", target.received)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
    keep.invalidate()
}
