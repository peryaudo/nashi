// SPDX-License-Identifier: Apache-2.0
// Compile probe: options of Publishers.Delay is a property of type ImmediateScheduler.SchedulerOptions?.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_Delay_options(_ r: Recorder) {
    let path: KeyPath<Publishers.Delay<Just<Int>, ImmediateScheduler>, ImmediateScheduler.SchedulerOptions?> = \.options
    _ = path
    r.record("compiles", true)
}
