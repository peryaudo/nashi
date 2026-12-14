// SPDX-License-Identifier: Apache-2.0
// Spec memo D6.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_units_alternate_input(_ r: Recorder) {
    typealias Stride = DispatchQueue.SchedulerTimeType.Stride
    let values: [Stride] = [.seconds(2), .seconds(0.5), .milliseconds(7), .microseconds(3), .nanoseconds(3)]
    r.record("nanoseconds", values.map { $0.magnitude })
}
