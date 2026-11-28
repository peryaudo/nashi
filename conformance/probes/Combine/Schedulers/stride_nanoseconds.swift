// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude of Stride.nanoseconds(_:) for 0, 999_999_999, 1_000_000_000, 1_500_000_000, 2_500_000_000, -1_500_000_000 (memo item S7).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_nanoseconds(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let values: [Int] = [0, 999_999_999, 1_000_000_000, 1_500_000_000, 2_500_000_000, -1_500_000_000]
    r.record("magnitudes", values.map { Stride.nanoseconds($0).magnitude })
}
