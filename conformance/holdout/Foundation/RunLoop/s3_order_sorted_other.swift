// SPDX-License-Identifier: Apache-2.0
// S3 with other orders: four messages scheduled with the orders 5, 3, 9, 4 for one mode: the order
// they are sent in.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var received: [String] = []
    @objc func take(_ argument: Any?) { received.append(argument as? String ?? "?") }
}

func probe_Foundation_RunLoop_s3_order_sorted_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s3_order_sorted_other.Z")
    let target = Target()
    for order in [5, 3, 9, 4] {
        RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: "order\(order)", order: order, modes: [mode])
    }
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_900_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while target.received.count < 4 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("sent", target.received)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
    keep.invalidate()
}
