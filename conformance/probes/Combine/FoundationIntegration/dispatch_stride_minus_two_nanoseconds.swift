// SPDX-License-Identifier: Apache-2.0
// Spec memo D25, construction before scheduling.
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_stride_minus_two_nanoseconds(_ r: Recorder) {
    let interval = DispatchQueue.SchedulerTimeType.Stride.nanoseconds(-2)
    r.record("magnitude", interval.magnitude)
}
