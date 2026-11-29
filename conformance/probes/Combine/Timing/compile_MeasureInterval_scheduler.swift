// SPDX-License-Identifier: Apache-2.0
// Compile probe: scheduler of Publishers.MeasureInterval is a property of type ImmediateScheduler.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_MeasureInterval_scheduler(_ r: Recorder) {
    let path: KeyPath<Publishers.MeasureInterval<Just<Int>, ImmediateScheduler>, ImmediateScheduler> = \.scheduler
    _ = path
    r.record("compiles", true)
}
