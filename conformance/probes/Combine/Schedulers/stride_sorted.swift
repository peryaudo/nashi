// SPDX-License-Identifier: Apache-2.0
// Probe of ImmediateScheduler.SchedulerTimeType.Stride.<(_:_:), ImmediateScheduler.SchedulerTimeType.Stride:Comparable, ImmediateScheduler.SchedulerTimeType.Stride: strides sorted, and min and max of them.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_sorted(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let values = [Stride(4), Stride(-4), Stride(0), Stride.seconds(1), Stride(4 + 1)]
    r.record("sorted", values.sorted().map { $0.magnitude })
    r.record("min", values.min()?.magnitude ?? 0)
    r.record("max", values.max()?.magnitude ?? 0)
}
