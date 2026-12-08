// SPDX-License-Identifier: Apache-2.0
// T11: the class property NSDate.timeIntervalSinceReferenceDate lies within 10 seconds of Date().
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t11_class_interval(_ r: Recorder) {
    let a = NSDate.timeIntervalSinceReferenceDate
    let b = Date().timeIntervalSinceReferenceDate
    r.record("within", abs(a - b) < 10)
}
