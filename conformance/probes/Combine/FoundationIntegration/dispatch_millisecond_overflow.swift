// SPDX-License-Identifier: Apache-2.0
// Spec memo D7.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_millisecond_overflow(_ r: Recorder) {
    r.record("magnitude", DispatchQueue.SchedulerTimeType.Stride.milliseconds(Int.max).magnitude)
}
