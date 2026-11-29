// SPDX-License-Identifier: Apache-2.0
// Compile probe: tolerance of Publishers.Delay is a property of type ImmediateScheduler.SchedulerTimeType.Stride.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_Delay_tolerance(_ r: Recorder) {
    let path: KeyPath<Publishers.Delay<Just<Int>, ImmediateScheduler>, ImmediateScheduler.SchedulerTimeType.Stride> = \.tolerance
    _ = path
    r.record("compiles", true)
}
