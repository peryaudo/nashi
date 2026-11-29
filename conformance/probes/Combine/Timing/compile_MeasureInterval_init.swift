// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(upstream:scheduler:) of Publishers.MeasureInterval takes the documented types without a default.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_MeasureInterval_init(_ r: Recorder) {
    let function: (Just<Int>, ImmediateScheduler) -> Publishers.MeasureInterval<Just<Int>, ImmediateScheduler> = Publishers.MeasureInterval.init(upstream:scheduler:)
    _ = function
    r.record("compiles", true)
}
