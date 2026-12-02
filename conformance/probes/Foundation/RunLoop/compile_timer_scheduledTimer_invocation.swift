// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_timer_scheduledTimer_invocation(_ r: Recorder) {
    let f = Timer.scheduledTimer(timeInterval:invocation:repeats:)
    _ = f
    r.record("compiled", true)
}
