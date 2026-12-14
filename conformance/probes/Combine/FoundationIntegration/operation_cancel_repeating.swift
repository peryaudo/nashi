// SPDX-License-Identifier: Apache-2.0
// Spec memo Q8.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_operation_cancel_repeating(_ r: Recorder) {
    final class State: @unchecked Sendable {
        private let lock = NSLock()
        private var times: [Date] = []
        var count: Int { lock.withLock { times.count } }
        var first: Date? { lock.withLock { times.first } }
        func append() { lock.withLock { times.append(Date()) } }
    }
    let state = State()

    let queue = OperationQueue()
    queue.isSuspended = true
    let link = queue.schedule(after: queue.now.advanced(by: .milliseconds(100)), interval: .milliseconds(50), tolerance: .zero, options: nil) { state.append() }
    let pending = queue.operations.first
    link.cancel()
    r.record("pending cancelled", pending?.isCancelled)
    queue.isSuspended = false
    r.record("ran", ProbeRunLoop.run(until: { state.count > 0 }, timeout: 0.3))
}
