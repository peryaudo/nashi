// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(upstream:dueTime:scheduler:options:) of Publishers.Debounce takes the documented types without a default.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_Debounce_init(_ r: Recorder) {
    let function: (Just<Int>, ImmediateScheduler.SchedulerTimeType.Stride, ImmediateScheduler, ImmediateScheduler.SchedulerOptions?) -> Publishers.Debounce<Just<Int>, ImmediateScheduler> = Publishers.Debounce.init(upstream:dueTime:scheduler:options:)
    _ = function
    r.record("compiles", true)
}
