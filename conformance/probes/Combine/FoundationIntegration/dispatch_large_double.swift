// SPDX-License-Identifier: Apache-2.0
// Spec memo D8.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_large_double(_ r: Recorder) {
    r.record("magnitude", DispatchQueue.SchedulerTimeType.Stride.seconds(1e300).magnitude)
}
