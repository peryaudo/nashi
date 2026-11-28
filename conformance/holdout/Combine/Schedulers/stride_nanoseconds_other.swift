// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude of Stride.nanoseconds(_:) for 1, 500_000_000, 3_500_000_000, -2_500_000_000 (memo item S7).
// The public set observes the same behavior with other inputs in stride_nanoseconds.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_nanoseconds_other(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let values: [Int] = [1, 500_000_000, 3_500_000_000, -2_500_000_000]
    r.record("magnitudes", values.map { Stride.nanoseconds($0).magnitude })
}
