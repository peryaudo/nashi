// SPDX-License-Identifier: Apache-2.0
// Spec memo D21.
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_stride_negative_infinity(_ r: Recorder) {
    r.record("magnitude", DispatchQueue.SchedulerTimeType.Stride.seconds(-Double.infinity).magnitude)
}
