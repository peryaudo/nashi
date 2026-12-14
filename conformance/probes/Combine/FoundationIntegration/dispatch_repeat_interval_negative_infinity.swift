// SPDX-License-Identifier: Apache-2.0
// Spec memo D23.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_repeat_interval_negative_infinity(_ r: Recorder) {
    final class Deliveries: @unchecked Sendable {
        private let lock = NSLock()
        private var count = 0
        var total: Int { lock.withLock { count } }
        func receive() { lock.withLock { count = min(count + 1, 2) } }
    }

    let queue = DispatchQueue(label: "repeat-interval")
    let deliveries = Deliveries()
    let link = queue.schedule(after: queue.now.advanced(by: .milliseconds(20)),
                              interval: .seconds(-Double.infinity), tolerance: .zero, options: nil) {
        deliveries.receive()
    }
    _ = ProbeRunLoop.run(until: { deliveries.total == 2 }, timeout: 0.2)
    link.cancel()
    r.record("deliveries, capped at two", deliveries.total)
}
