// SPDX-License-Identifier: Apache-2.0
// Compile probe: upstream of Publishers.Timeout is a property of type Just<Int>.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_Timeout_upstream(_ r: Recorder) {
    let path: KeyPath<Publishers.Timeout<Just<Int>, ImmediateScheduler>, Just<Int>> = \.upstream
    _ = path
    r.record("compiles", true)
}
