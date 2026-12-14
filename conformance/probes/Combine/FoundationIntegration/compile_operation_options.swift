// SPDX-License-Identifier: Apache-2.0
// Spec memo RL / OQ / DQO.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_compile_operation_options(_ r: Recorder) {
    func sendable<T: Sendable>(_ options: T.Type) {}
    sendable(OperationQueue.SchedulerOptions.self)
    r.record("compiles", true)
}
