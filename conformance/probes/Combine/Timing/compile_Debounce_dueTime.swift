// SPDX-License-Identifier: Apache-2.0
// Compile probe: dueTime of Publishers.Debounce is a property of type ImmediateScheduler.SchedulerTimeType.Stride.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_Debounce_dueTime(_ r: Recorder) {
    let path: KeyPath<Publishers.Debounce<Just<Int>, ImmediateScheduler>, ImmediateScheduler.SchedulerTimeType.Stride> = \.dueTime
    _ = path
    r.record("compiles", true)
}
