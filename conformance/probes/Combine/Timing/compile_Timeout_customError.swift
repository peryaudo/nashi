// SPDX-License-Identifier: Apache-2.0
// Compile probe: customError of Publishers.Timeout is a property of type (() -> Never)?.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_Timeout_customError(_ r: Recorder) {
    let path: KeyPath<Publishers.Timeout<Just<Int>, ImmediateScheduler>, (() -> Never)?> = \.customError
    _ = path
    r.record("compiles", true)
}
