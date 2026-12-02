// SPDX-License-Identifier: Apache-2.0
// F1: the state of timers in no loop made with init(fire:interval:repeats:block:) and the interval 5.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_f1_state_init_fire(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 4_000_000_000)
    let repeating = Timer(fire: date, interval: 5, repeats: true) { _ in }
    let once = Timer(fire: date, interval: 5, repeats: false) { _ in }
    r.record("isValid", [repeating.isValid, once.isValid])
    r.record("timeInterval", [repeating.timeInterval, once.timeInterval])
    r.record("tolerance", [repeating.tolerance, once.tolerance])
    r.record("userInfo_is_nil", [repeating.userInfo == nil, once.userInfo == nil])
    repeating.invalidate()
    once.invalidate()
}
