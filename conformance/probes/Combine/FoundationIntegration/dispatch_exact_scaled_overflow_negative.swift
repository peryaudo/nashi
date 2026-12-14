// SPDX-License-Identifier: Apache-2.0
// Spec memo D22.
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_exact_scaled_overflow_negative(_ r: Recorder) {
    let input: Int = -10_000_000_000
    r.record("magnitude", DispatchQueue.SchedulerTimeType.Stride(exactly: input)?.magnitude)
}
