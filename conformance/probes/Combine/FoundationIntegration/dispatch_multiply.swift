// SPDX-License-Identifier: Apache-2.0
// Spec memo D9.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_multiply(_ r: Recorder) {
    typealias Stride = DispatchQueue.SchedulerTimeType.Stride
    r.record("seconds product", (Stride.seconds(1) * .seconds(2)).magnitude)
    r.record("nanoseconds product", (Stride.nanoseconds(3) * .nanoseconds(4)).magnitude)
}
