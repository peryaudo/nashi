// SPDX-License-Identifier: Apache-2.0
// Bounds the end of the process of memo item S13: * whose exact product is at or near the ends of Int (Int.max * 1, (Int.max / 2) * 2, (Int.min / 2) * 2, Int.max * -1).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_overflow_multiply_bound(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let pairs: [(Stride, Stride)] = [
        (Stride(Int.max), Stride(1)),
        (Stride(Int.max / 2), Stride(2)),
        (Stride(Int.min / 2), Stride(2)),
        (Stride(Int.max), Stride(-1)),
    ]
    r.record("*", pairs.map { ($0.0 * $0.1).magnitude })
}
