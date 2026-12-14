// SPDX-License-Identifier: Apache-2.0
// Spec memo D16 / DQO.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_options_fields(_ r: Recorder) {
    let group = DispatchGroup()
    var options = DispatchQueue.SchedulerOptions(qos: .utility, flags: .barrier, group: group)
    r.record("explicit QoS", options.qos == .utility)
    r.record("explicit flags", options.flags == .barrier)
    r.record("explicit group", options.group === group)
    options.qos = .background
    options.flags = []
    options.group = nil
    r.record("updated", options.qos == .background && options.flags.isEmpty && options.group == nil)
}
