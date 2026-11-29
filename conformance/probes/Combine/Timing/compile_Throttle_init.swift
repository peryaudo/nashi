// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(upstream:interval:scheduler:latest:) of Publishers.Throttle takes the documented types without a default.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_Throttle_init(_ r: Recorder) {
    let function: (Just<Int>, ImmediateScheduler.SchedulerTimeType.Stride, ImmediateScheduler, Bool) -> Publishers.Throttle<Just<Int>, ImmediateScheduler> = Publishers.Throttle.init(upstream:interval:scheduler:latest:)
    _ = function
    r.record("compiles", true)
}
