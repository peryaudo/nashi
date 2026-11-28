// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: <, <=, >, >= for the pairs (20, 20 + 1), (20 + 1, 20), (20, 20), (-1, 0), (Int.min, Int.max) (memo item S11).
// The public set observes the same behavior with other inputs in stride_compare.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_compare_other(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let pairs: [(Stride, Stride)] = [(Stride(20), Stride(20 + 1)), (Stride(20 + 1), Stride(20)), (Stride(20), Stride(20)), (Stride(-1), Stride(0)), (Stride(Int.min), Stride(Int.max))]
    r.record("<", pairs.map { $0.0 < $0.1 })
    r.record("<=", pairs.map { $0.0 <= $0.1 })
    r.record(">", pairs.map { $0.0 > $0.1 })
    r.record(">=", pairs.map { $0.0 >= $0.1 })
}
