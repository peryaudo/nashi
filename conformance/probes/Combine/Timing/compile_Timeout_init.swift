// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(upstream:interval:scheduler:options:customError:) of Publishers.Timeout takes the documented types without a default.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_Timeout_init(_ r: Recorder) {
    let function: (Just<Int>, ImmediateScheduler.SchedulerTimeType.Stride, ImmediateScheduler, ImmediateScheduler.SchedulerOptions?, (() -> Never)?) -> Publishers.Timeout<Just<Int>, ImmediateScheduler> = Publishers.Timeout.init(upstream:interval:scheduler:options:customError:)
    _ = function
    r.record("compiles", true)
}
