// SPDX-License-Identifier: Apache-2.0
// Spec memo Q7.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_operation_repeating_first(_ r: Recorder) {
    final class State: @unchecked Sendable {
        private let lock = NSLock()
        private var times: [Date] = []
        var count: Int { lock.withLock { times.count } }
        var first: Date? { lock.withLock { times.first } }
        func append() { lock.withLock { times.append(Date()) } }
    }
    let state = State()

    let queue = OperationQueue()
    let before = Date()
    let link = queue.schedule(after: queue.now, interval: .milliseconds(100), tolerance: .zero, options: nil) { state.append() }
    _ = ProbeRunLoop.run(until: { state.count > 0 }, timeout: 0.35)
    link.cancel()
    r.record("first delayed by interval", state.first.map { $0.timeIntervalSince(before) >= 0.095 })
}
