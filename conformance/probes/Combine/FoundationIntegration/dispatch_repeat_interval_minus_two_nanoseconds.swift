// SPDX-License-Identifier: Apache-2.0
// Spec memo D24.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_repeat_interval_minus_two_nanoseconds(_ r: Recorder) {
    final class Delivery: @unchecked Sendable {
        private let lock = NSLock()
        private var delivered = false

        var occurred: Bool { lock.withLock { delivered } }
        func receive() { lock.withLock { delivered = true } }
    }

    let queue = DispatchQueue(label: "negative-repeat-interval")
    let delivery = Delivery()
    let link = queue.schedule(after: queue.now.advanced(by: .milliseconds(20)),
                              interval: .nanoseconds(-2), tolerance: .zero, options: nil) {
        delivery.receive()
    }
    r.record("scheduleReturned", true)
    let actionRan = ProbeRunLoop.run(until: { delivery.occurred }, timeout: 0.2)
    link.cancel()
    r.record("actionRan", actionRan)
}
