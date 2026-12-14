// SPDX-License-Identifier: Apache-2.0
// Spec memo D5.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_exact(_ r: Recorder) {
    typealias Stride = DispatchQueue.SchedulerTimeType.Stride
    r.record("small", Stride(exactly: 7)?.magnitude)
    r.record("unsigned max", Stride(exactly: UInt64.max)?.magnitude)
}
