// SPDX-License-Identifier: Apache-2.0
// Compile probe: magnitude of the stride is an Int that can be assigned.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Stride_magnitude(_ r: Recorder) {
    let path: WritableKeyPath<ImmediateScheduler.SchedulerTimeType.Stride, Int> = \ImmediateScheduler.SchedulerTimeType.Stride.magnitude
    _ = path
    r.record("compiles", true)
}
