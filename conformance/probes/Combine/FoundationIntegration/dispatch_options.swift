// SPDX-License-Identifier: Apache-2.0
// Spec memo D16.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_options(_ r: Recorder) {
    let defaults = DispatchQueue.SchedulerOptions()
    r.record("unspecified QoS", defaults.qos == .unspecified)
    r.record("empty flags", defaults.flags.isEmpty)
    r.record("no group", defaults.group == nil)
}
