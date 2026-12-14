// SPDX-License-Identifier: Apache-2.0
// Spec memo R15.
import Foundation
import Dispatch
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_run_loop_later_deadline(_ r: Recorder) {
    final class State: @unchecked Sendable {
        private let lock = NSLock()
        private var times: [Date] = []
        var count: Int { lock.withLock { times.count } }
        var first: Date? { lock.withLock { times.first } }
        func append() { lock.withLock { times.append(Date()) } }
    }
    let state = State()

    let queue = RunLoop.main
    queue.schedule(after: queue.now.advanced(by: .milliseconds(225)), tolerance: .zero, options: nil) { state.append() }

    r.record("early", ProbeRunLoop.run(until: { state.count > 0 }, timeout: 0.075))
    r.record("eventually", ProbeRunLoop.run(until: { state.count > 0 }, timeout: 0.35))
}
