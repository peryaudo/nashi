// SPDX-License-Identifier: Apache-2.0
// K2: whether `Timer(fireDate:interval:repeats:block:)` builds, and the state of the timer it gives
// (the records of F1 and F3).
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_k2_fireDate_block(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 4_000_000_000)
    let repeating = Timer(fireDate: date, interval: 5, repeats: true) { _ in }
    let once = Timer(fireDate: date, interval: 5, repeats: false) { _ in }
    r.record("isValid", repeating.isValid)
    r.record("timeInterval_repeating", repeating.timeInterval)
    r.record("timeInterval_nonrepeating", once.timeInterval)
    r.record("tolerance", repeating.tolerance)
    r.record("userInfo_is_nil", repeating.userInfo == nil)
    r.record("fireDate_equal", repeating.fireDate == date)
    repeating.invalidate()
    once.invalidate()
}
