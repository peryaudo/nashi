// SPDX-License-Identifier: Apache-2.0
// Spec memo R4.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_run_loop_units_alternate_input(_ r: Recorder) {
    typealias Stride = RunLoop.SchedulerTimeType.Stride
    let values: [Stride] = [.seconds(3), .seconds(0.25), .milliseconds(2750), .microseconds(3), .nanoseconds(3)]
    r.record("seconds", values.map { String($0.timeInterval) })
}
