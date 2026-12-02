// SPDX-License-Identifier: Apache-2.0
// K1: whether `Timer()` builds, and the state of the timer it gives.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_k1_timer_init(_ r: Recorder) {
    let timer = Timer()
    r.record("isValid", timer.isValid)
    r.record("timeInterval", timer.timeInterval)
    r.record("tolerance", timer.tolerance)
    timer.fire()
    r.record("fire_returned", true)
    timer.invalidate()
    r.record("isValid_after_invalidate", timer.isValid)
}
