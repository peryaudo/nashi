// SPDX-License-Identifier: Apache-2.0
// Spec memo D1.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_time(_ r: Recorder) {
    let time = DispatchTime(uptimeNanoseconds: 1_000_000_000)
    r.record("same time", DispatchQueue.SchedulerTimeType(time).dispatchTime == time)
}
