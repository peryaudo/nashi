// SPDX-License-Identifier: Apache-2.0
// Spec memo D23, construction before scheduling.
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_stride_negative_interval(_ r: Recorder) {
    let interval = DispatchQueue.SchedulerTimeType.Stride.seconds(-1)
    r.record("magnitude", interval.magnitude)
}
