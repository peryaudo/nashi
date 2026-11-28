// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude of Stride.milliseconds(_:) for 0, 501, 1499, 3000, 3500, -501, -2500 (memo item S7).
// The public set observes the same behavior with other inputs in stride_milliseconds.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_milliseconds_other(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let values: [Int] = [0, 501, 1499, 3000, 3500, -501, -2500]
    r.record("magnitudes", values.map { Stride.milliseconds($0).magnitude })
}
