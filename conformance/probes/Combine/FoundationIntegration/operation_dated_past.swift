// SPDX-License-Identifier: Apache-2.0
// Spec memo Q12.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_operation_dated_past(_ r: Recorder) {
    final class State: @unchecked Sendable {
        private let lock = NSLock()
        private var times: [Date] = []
        var count: Int { lock.withLock { times.count } }
        var first: Date? { lock.withLock { times.first } }
        func append() { lock.withLock { times.append(Date()) } }
    }
    let state = State()

    let queue = OperationQueue()
    queue.schedule(after: queue.now.advanced(by: -1), tolerance: .zero, options: nil) { state.append() }
    r.record("ran", ProbeRunLoop.run(until: { state.count > 0 }, timeout: 0.2))
}
