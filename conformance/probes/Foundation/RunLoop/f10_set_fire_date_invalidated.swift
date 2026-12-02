// SPDX-License-Identifier: Apache-2.0
// F10: fireDate set on an invalidated timer, read back.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_f10_set_fire_date_invalidated(_ r: Recorder) {
    let original = Date(timeIntervalSinceReferenceDate: 4_000_000_000)
    let set = Date(timeIntervalSinceReferenceDate: 3_000_000_000)
    let timer = Timer(fire: original, interval: 5, repeats: true) { _ in }
    timer.invalidate()
    r.record("invalidated", true)
    timer.fireDate = set
    r.record("equals_set", timer.fireDate == set)
    r.record("equals_original", timer.fireDate == original)
}
