// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(upstream:interval:tolerance:scheduler:options:) of Publishers.Delay takes the documented types; options has the default nil.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_Delay_init(_ r: Recorder) {
    let function: (Just<Int>, ImmediateScheduler.SchedulerTimeType.Stride, ImmediateScheduler.SchedulerTimeType.Stride, ImmediateScheduler, ImmediateScheduler.SchedulerOptions?) -> Publishers.Delay<Just<Int>, ImmediateScheduler> = Publishers.Delay.init(upstream:interval:tolerance:scheduler:options:)
    _ = function
    let defaulted: Publishers.Delay<Just<Int>, ImmediateScheduler> = Publishers.Delay(upstream: Just(1), interval: 1, tolerance: 1, scheduler: ImmediateScheduler.shared)
    _ = defaulted
    r.record("compiles", true)
}
