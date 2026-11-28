// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude of + and - for the pairs (3, 4), (-3, 4), (0, 4) (memo item S12).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_add_subtract(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let pairs: [(Stride, Stride)] = [(Stride(3), Stride(4)), (Stride(-3), Stride(4)), (Stride(0), Stride(4))]
    r.record("+", pairs.map { ($0.0 + $0.1).magnitude })
    r.record("-", pairs.map { ($0.0 - $0.1).magnitude })
}
