// SPDX-License-Identifier: Apache-2.0
// Spec memo Q5.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_operation_alternate_deadline(_ r: Recorder) {
    final class State: @unchecked Sendable {
        private let lock = NSLock()
        private var times: [Date] = []
        var count: Int { lock.withLock { times.count } }
        var first: Date? { lock.withLock { times.first } }
        func append() { lock.withLock { times.append(Date()) } }
    }
    let state = State()

    let queue = OperationQueue()
    queue.schedule(after: queue.now.advanced(by: .milliseconds(240)), tolerance: .zero, options: nil) { state.append() }
    r.record("enqueued", queue.operationCount)
    r.record("early", ProbeRunLoop.run(until: { state.count > 0 }, timeout: 0.075))
    r.record("eventually", ProbeRunLoop.run(until: { state.count > 0 }, timeout: 0.35))
}
