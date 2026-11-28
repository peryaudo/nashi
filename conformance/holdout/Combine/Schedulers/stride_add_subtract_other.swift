// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude of + and - for the pairs (6, 15), (-6, 15), (0, 15) (memo item S12).
// The public set observes the same behavior with other inputs in stride_add_subtract.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_add_subtract_other(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let pairs: [(Stride, Stride)] = [(Stride(6), Stride(15)), (Stride(-6), Stride(15)), (Stride(0), Stride(15))]
    r.record("+", pairs.map { ($0.0 + $0.1).magnitude })
    r.record("-", pairs.map { ($0.0 - $0.1).magnitude })
}
