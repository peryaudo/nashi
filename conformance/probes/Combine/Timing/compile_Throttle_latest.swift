// SPDX-License-Identifier: Apache-2.0
// Compile probe: latest of Publishers.Throttle is a property of type Bool.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_Throttle_latest(_ r: Recorder) {
    let path: KeyPath<Publishers.Throttle<Just<Int>, ImmediateScheduler>, Bool> = \.latest
    _ = path
    r.record("compiles", true)
}
