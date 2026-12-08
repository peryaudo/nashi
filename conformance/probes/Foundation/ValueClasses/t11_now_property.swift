// SPDX-License-Identifier: Apache-2.0
// T11: NSDate.now lies within 10 seconds of Date().
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t11_now_property(_ r: Recorder) {
    let a = NSDate.now.timeIntervalSinceReferenceDate
    let b = Date().timeIntervalSinceReferenceDate
    r.record("within", abs(a - b) < 10)
}
