// SPDX-License-Identifier: Apache-2.0
// Spec memo Q9.
import Foundation
import Dispatch
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_operation_main_schedule(_ r: Recorder) {
    final class State: @unchecked Sendable {
        var mainThread: Bool?
    }
    let state = State()
    OperationQueue.main.schedule(options: nil) { state.mainThread = Thread.isMainThread }
    r.record("inline", state.mainThread != nil)
    _ = ProbeRunLoop.run(until: { state.mainThread != nil }, timeout: 0.2)
    r.record("on main", state.mainThread)
}
