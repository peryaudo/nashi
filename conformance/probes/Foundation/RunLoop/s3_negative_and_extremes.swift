// SPDX-License-Identifier: Apache-2.0
// S3: messages scheduled with the orders 1, Int.max, -1, Int.min, 0, in that sequence: the order
// they are sent in.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var received: [String] = []
    @objc func take(_ argument: Any?) { received.append(argument as? String ?? "?") }
}

func probe_Foundation_RunLoop_s3_negative_and_extremes(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s3_negative_and_extremes.A")
    let target = Target()
    let orders: [(String, Int)] = [("one", 1), ("max", Int.max), ("minus_one", -1), ("min", Int.min), ("zero", 0)]
    for (name, order) in orders {
        RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: name, order: order, modes: [mode])
    }
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while target.received.count < orders.count && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("sent", target.received)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
    keep.invalidate()
}
