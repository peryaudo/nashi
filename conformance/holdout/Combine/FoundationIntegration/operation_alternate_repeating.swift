// SPDX-License-Identifier: Apache-2.0
// Spec memo Q6.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_operation_alternate_repeating(_ r: Recorder) {
    final class State: @unchecked Sendable {
        private let lock = NSLock()
        private var times: [Date] = []
        var count: Int { lock.withLock { times.count } }
        var first: Date? { lock.withLock { times.first } }
        func append() { lock.withLock { times.append(Date()) } }
    }
    let state = State()

        let queue = OperationQueue()
        let link = queue.schedule(after: queue.now, interval: .milliseconds(120), tolerance: .zero, options: nil) { state.append() }
        ProbeRunLoop.run(for: 0.55)
        link.cancel()
        r.record("ran", state.count > 0)
        r.record("repeated", state.count > 1)
}
