// SPDX-License-Identifier: Apache-2.0
// Bounds the end of the process of memo item S13: + whose exact sum is Int.max or near it (Int.max + 0, (Int.max - 1) + 1, Int.max + -1, Int.min + Int.max).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_overflow_add_bound(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let pairs: [(Stride, Stride)] = [
        (Stride(Int.max), Stride(0)),
        (Stride(Int.max - 1), Stride(1)),
        (Stride(Int.max), Stride(-1)),
        (Stride(Int.min), Stride(Int.max)),
    ]
    r.record("+", pairs.map { ($0.0 + $0.1).magnitude })
}
