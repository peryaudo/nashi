// SPDX-License-Identifier: Apache-2.0
// Compile probe: timeout on an upstream whose failure is Never builds without customError, with customError nil, and with a closure that never returns, which is never run (memo item K2).
import Combine
import ProbeKit

func probe_Combine_Timing_compile_timeout_never(_ r: Recorder) {
    let a = Just(1).timeout(1, scheduler: ImmediateScheduler.shared)
    let b = Just(1).timeout(1, scheduler: ImmediateScheduler.shared, customError: nil)
    let c = Just(1).timeout(1, scheduler: ImmediateScheduler.shared, options: nil, customError: { fatalError() })
    let closure: (() -> Never)? = c.customError
    _ = (a, b, closure)
    r.record("compiles", true)
}
