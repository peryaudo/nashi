// SPDX-License-Identifier: Apache-2.0
// Spec memo R15.
import Foundation
import Dispatch
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_run_loop_alternate_dated_past(_ r: Recorder) {
    final class State: @unchecked Sendable {
        private let lock = NSLock()
        private var times: [Date] = []
        var count: Int { lock.withLock { times.count } }
        var first: Date? { lock.withLock { times.first } }
        func append() { lock.withLock { times.append(Date()) } }
    }
    let state = State()

    let loop = RunLoop.main
    loop.schedule(after: loop.now.advanced(by: -2), tolerance: .zero, options: nil) { state.append() }
    r.record("inline", state.count)
    r.record("ran", ProbeRunLoop.run(until: { state.count > 0 }, timeout: 0.2))
}
