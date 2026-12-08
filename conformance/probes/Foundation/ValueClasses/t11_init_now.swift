// SPDX-License-Identifier: Apache-2.0
// T11: NSDate() lies within 10 seconds of Date().
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t11_init_now(_ r: Recorder) {
    let a = NSDate().timeIntervalSinceReferenceDate
    let b = Date().timeIntervalSinceReferenceDate
    r.record("within", abs(a - b) < 10)
}
