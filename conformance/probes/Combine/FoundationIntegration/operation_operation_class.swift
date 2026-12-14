// SPDX-License-Identifier: Apache-2.0
// Spec memo Q4.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_operation_operation_class(_ r: Recorder) {
    final class State: @unchecked Sendable {
        private let lock = NSLock()
        private var times: [Date] = []
        var count: Int { lock.withLock { times.count } }
        var first: Date? { lock.withLock { times.first } }
        func append() { lock.withLock { times.append(Date()) } }
    }
    let state = State()

        let queue = OperationQueue()
        queue.maxConcurrentOperationCount = 1
        queue.isSuspended = true
        queue.schedule(options: nil) { state.append() }
        r.record("block operation", queue.operations.first is BlockOperation)
        queue.isSuspended = false
        r.record("after resume", ProbeRunLoop.run(until: { state.count > 0 }, timeout: 0.25))
}
