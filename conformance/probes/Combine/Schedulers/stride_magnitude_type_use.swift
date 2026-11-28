// SPDX-License-Identifier: Apache-2.0
// Probe of ImmediateScheduler.SchedulerTimeType.Stride.Magnitude, ImmediateScheduler.SchedulerTimeType.Stride.magnitude: magnitude used as a value of Magnitude in arithmetic and comparison.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_magnitude_type_use(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let a: Stride.Magnitude = Stride(5).magnitude
    let b: Stride.Magnitude = Stride(-5).magnitude
    r.record("sum", a + b)
    r.record("a > b", a > b)
    r.record("max magnitude", Stride.Magnitude.max == Int.max)
}
