// SPDX-License-Identifier: Apache-2.0
// Spec memo R16.
import Foundation
import Dispatch
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_run_loop_repeating_cancel(_ r: Recorder) {
    final class State: @unchecked Sendable {
        private let lock = NSLock()
        private var times: [Date] = []
        var count: Int { lock.withLock { times.count } }
        var first: Date? { lock.withLock { times.first } }
        func append() { lock.withLock { times.append(Date()) } }
    }
    let state = State()

    let queue = RunLoop.main
    let link = queue.schedule(after: queue.now.advanced(by: .milliseconds(50)), interval: .milliseconds(50), tolerance: .zero, options: nil) { state.append() }
    r.record("repeated", ProbeRunLoop.run(until: { state.count >= 4 }, timeout: 0.4))
    link.cancel()
    let before = state.count
    r.record("continued after cancel", ProbeRunLoop.run(until: { state.count > before }, timeout: 0.2))
}
