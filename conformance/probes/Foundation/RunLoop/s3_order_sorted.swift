// SPDX-License-Identifier: Apache-2.0
// S3: three messages scheduled with the orders 2, 0, 1 for one mode: the order they are sent in.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var received: [String] = []
    @objc func take(_ argument: Any?) { received.append(argument as? String ?? "?") }
}

func probe_Foundation_RunLoop_s3_order_sorted(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s3_order_sorted.A")
    let target = Target()
    for order in [2, 0, 1] {
        RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: "order\(order)", order: order, modes: [mode])
    }
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while target.received.count < 3 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("sent", target.received)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
    keep.invalidate()
}
