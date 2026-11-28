// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude of Stride.microseconds(_:) for 0, 999_999, 1_000_000, 1_500_000, 2_500_000, -1_500_000 (memo item S7).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_microseconds(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let values: [Int] = [0, 999_999, 1_000_000, 1_500_000, 2_500_000, -1_500_000]
    r.record("magnitudes", values.map { Stride.microseconds($0).magnitude })
}
