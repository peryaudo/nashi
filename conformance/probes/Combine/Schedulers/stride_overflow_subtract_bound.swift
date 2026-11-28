// SPDX-License-Identifier: Apache-2.0
// Bounds the end of the process of memo item S13: - whose exact difference is Int.min or near it (Int.min - 0, (Int.min + 1) - 1, Int.min - -1, Int.max - Int.max).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_overflow_subtract_bound(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let pairs: [(Stride, Stride)] = [
        (Stride(Int.min), Stride(0)),
        (Stride(Int.min + 1), Stride(1)),
        (Stride(Int.min), Stride(-1)),
        (Stride(Int.max), Stride(Int.max)),
    ]
    r.record("-", pairs.map { ($0.0 - $0.1).magnitude })
}
