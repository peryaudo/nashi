// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude of Stride.milliseconds(_:) for 0, 1, 499, 500, 999, 1000, 1500, 2500, -1, -999, -1000, -1500 (memo item S7).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_milliseconds(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let values: [Int] = [0, 1, 499, 500, 999, 1000, 1500, 2500, -1, -999, -1000, -1500]
    r.record("magnitudes", values.map { Stride.milliseconds($0).magnitude })
}
