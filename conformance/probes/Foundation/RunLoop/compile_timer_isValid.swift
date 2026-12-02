// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_timer_isValid(_ r: Recorder) {
    let path: KeyPath<Timer, Bool> = \Timer.isValid
    _ = path
    r.record("compiled", true)
}
