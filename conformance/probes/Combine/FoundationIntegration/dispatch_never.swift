// SPDX-License-Identifier: Apache-2.0
// Spec memo D11.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_never(_ r: Recorder) {
    r.record("magnitude", DispatchQueue.SchedulerTimeType.Stride(DispatchTimeInterval.never).magnitude)
}
