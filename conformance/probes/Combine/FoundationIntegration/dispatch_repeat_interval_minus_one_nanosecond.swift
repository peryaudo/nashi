// SPDX-License-Identifier: Apache-2.0
// Spec memo D24.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_repeat_interval_minus_one_nanosecond(_ r: Recorder) {
    final class Delivery: @unchecked Sendable {
        private let lock = NSLock()
        private var ran = false
        var didRun: Bool { lock.withLock { ran } }
        func mark() { lock.withLock { ran = true } }
    }

    let queue = DispatchQueue(label: "repeat-interval")
    let delivery = Delivery()
    let link = queue.schedule(after: queue.now.advanced(by: .milliseconds(20)),
                              interval: .nanoseconds(-1), tolerance: .zero, options: nil) {
        delivery.mark()
    }
    defer { link.cancel() }
    r.record("schedule returned", true)
    r.record("action ran", ProbeRunLoop.run(until: { delivery.didRun }, timeout: 0.2))
}
