// SPDX-License-Identifier: Apache-2.0
// Spec memo D3.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_advance(_ r: Recorder) {
    let time = DispatchQueue.SchedulerTimeType(DispatchTime(uptimeNanoseconds: 1_000_000_000))
    r.record("advanced", time.advanced(by: .seconds(1)).dispatchTime.uptimeNanoseconds)
}
