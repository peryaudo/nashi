// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_timer_timeInterval(_ r: Recorder) {
    let path: KeyPath<Timer, TimeInterval> = \Timer.timeInterval
    _ = path
    r.record("compiled", true)
}
