// SPDX-License-Identifier: Apache-2.0
// Spec memo R13.
import Foundation
import Dispatch
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_run_loop_immediate_schedule(_ r: Recorder) {
    final class State: @unchecked Sendable {
        private let lock = NSLock()
        private var times: [Date] = []
        var count: Int { lock.withLock { times.count } }
        var first: Date? { lock.withLock { times.first } }
        func append() { lock.withLock { times.append(Date()) } }
    }
    let state = State()

    RunLoop.main.schedule(options: nil) { state.append() }
    r.record("inline", state.count)
    r.record("after turn", ProbeRunLoop.run(until: { state.count > 0 }, timeout: 0.15))
}
