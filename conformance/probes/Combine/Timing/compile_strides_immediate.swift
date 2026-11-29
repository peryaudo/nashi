// SPDX-License-Identifier: Apache-2.0
// Compile probe: with ImmediateScheduler.shared the length of the operators can be written as an integer and as a floating-point literal (memo item K1).
import Combine
import ProbeKit

func probe_Combine_Timing_compile_strides_immediate(_ r: Recorder) {
    let a = Just(1).debounce(for: 1, scheduler: ImmediateScheduler.shared)
    let b = Just(1).throttle(for: 1.5, scheduler: ImmediateScheduler.shared, latest: false)
    let c = Just(1).delay(for: 2, tolerance: 0.5, scheduler: ImmediateScheduler.shared)
    let d = Just(1).timeout(2.5, scheduler: ImmediateScheduler.shared)
    _ = (a, b, c, d)
    r.record("compiles", true)
}
