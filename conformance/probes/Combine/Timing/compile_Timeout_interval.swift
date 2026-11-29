// SPDX-License-Identifier: Apache-2.0
// Compile probe: interval of Publishers.Timeout is a property of type ImmediateScheduler.SchedulerTimeType.Stride.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_Timeout_interval(_ r: Recorder) {
    let path: KeyPath<Publishers.Timeout<Just<Int>, ImmediateScheduler>, ImmediateScheduler.SchedulerTimeType.Stride> = \.interval
    _ = path
    r.record("compiles", true)
}
