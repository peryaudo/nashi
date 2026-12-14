// SPDX-License-Identifier: Apache-2.0
// Spec memo D16 / DQO.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_alternate_options(_ r: Recorder) {
    let group = DispatchGroup()
    var options = DispatchQueue.SchedulerOptions(qos: .background, flags: .barrier, group: group)
    r.record("explicit QoS", options.qos == .background)
    r.record("explicit flags", options.flags == .barrier)
    r.record("explicit group", options.group === group)
    options.qos = .userInitiated
    options.flags = []
    options.group = nil
    r.record("updated", options.qos == .userInitiated && options.flags.isEmpty && options.group == nil)
}
