// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude of Stride.seconds(_:) with a Double for 1.25, 1.5, 4.5, 0.75, -1.5, -4.5, -0.25 (memo item S6).
// The public set observes the same behavior with other inputs in stride_seconds_double.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_seconds_double_other(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let values: [Double] = [1.25, 1.5, 4.5, 0.75, -1.5, -4.5, -0.25]
    r.record("magnitudes", values.map { Stride.seconds($0).magnitude })
}
