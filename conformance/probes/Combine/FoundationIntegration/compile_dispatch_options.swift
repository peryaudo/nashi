// SPDX-License-Identifier: Apache-2.0
// Spec memo RL / OQ / DQO.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_compile_dispatch_options(_ r: Recorder) {
    func sendable<T: Sendable>(_ options: T.Type) {}
    sendable(DispatchQueue.SchedulerOptions.self)
    func check(_ group: DispatchGroup) {
        var options = DispatchQueue.SchedulerOptions(qos: .utility, flags: .barrier, group: group)
        options.qos = .background
        options.flags = []
        options.group = nil
    }
    _ = check
    r.record("compiles", true)
}
