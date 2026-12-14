// SPDX-License-Identifier: Apache-2.0
// Spec memo D24, construction before scheduling.
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_stride_minus_one_nanosecond(_ r: Recorder) {
    let interval = DispatchQueue.SchedulerTimeType.Stride.nanoseconds(-1)
    r.record("magnitude", interval.magnitude)
}
