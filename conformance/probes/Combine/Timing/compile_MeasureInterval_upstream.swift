// SPDX-License-Identifier: Apache-2.0
// Compile probe: upstream of Publishers.MeasureInterval is a property of type Just<Int>.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_MeasureInterval_upstream(_ r: Recorder) {
    let path: KeyPath<Publishers.MeasureInterval<Just<Int>, ImmediateScheduler>, Just<Int>> = \.upstream
    _ = path
    r.record("compiles", true)
}
