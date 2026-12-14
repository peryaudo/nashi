// SPDX-License-Identifier: Apache-2.0
// Spec memo D8.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_nan(_ r: Recorder) {
    r.record("magnitude", DispatchQueue.SchedulerTimeType.Stride.seconds(Double.nan).magnitude)
}
