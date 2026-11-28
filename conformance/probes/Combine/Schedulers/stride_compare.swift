// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: <, <=, >, >= for the pairs (3, 3 + 1), (3 + 1, 3), (3, 3), (-1, 0), (Int.min, Int.max) (memo item S11).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_compare(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let pairs: [(Stride, Stride)] = [(Stride(3), Stride(3 + 1)), (Stride(3 + 1), Stride(3)), (Stride(3), Stride(3)), (Stride(-1), Stride(0)), (Stride(Int.min), Stride(Int.max))]
    r.record("<", pairs.map { $0.0 < $0.1 })
    r.record("<=", pairs.map { $0.0 <= $0.1 })
    r.record(">", pairs.map { $0.0 > $0.1 })
    r.record(">=", pairs.map { $0.0 >= $0.1 })
}
