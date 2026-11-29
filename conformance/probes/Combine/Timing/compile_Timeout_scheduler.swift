// SPDX-License-Identifier: Apache-2.0
// Compile probe: scheduler of Publishers.Timeout is a property of type ImmediateScheduler.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_Timeout_scheduler(_ r: Recorder) {
    let path: KeyPath<Publishers.Timeout<Just<Int>, ImmediateScheduler>, ImmediateScheduler> = \.scheduler
    _ = path
    r.record("compiles", true)
}
