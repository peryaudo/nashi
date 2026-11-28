// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude of Stride.seconds(_:) with a Double for 2.0, 2.25, 2.5, 2.75, 3.5, 0.5, -0.5, -2.5, -2.75 (memo item S6).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_seconds_double(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let values: [Double] = [2.0, 2.25, 2.5, 2.75, 3.5, 0.5, -0.5, -2.5, -2.75]
    r.record("magnitudes", values.map { Stride.seconds($0).magnitude })
}
