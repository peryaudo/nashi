// SPDX-License-Identifier: Apache-2.0
// F12: timeInterval, tolerance, and isValid of a repeating timer made with the interval 0.5 and the
// tolerance 0.25, after invalidate().
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_f12_state_after_invalidate(_ r: Recorder) {
    let timer = Timer(timeInterval: 0.5, repeats: true) { _ in }
    timer.tolerance = 0.25
    timer.invalidate()
    r.record("timeInterval", timer.timeInterval)
    r.record("tolerance", timer.tolerance)
    r.record("isValid", timer.isValid)
}
