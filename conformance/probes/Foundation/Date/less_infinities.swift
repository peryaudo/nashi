// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_less_infinities(_ r: Recorder) {
    let low = Date(timeIntervalSinceReferenceDate: -.infinity)
    let high = Date(timeIntervalSinceReferenceDate: .infinity)
    r.record("lowLessThanHigh", low < high)
    r.record("lowLessThanPast", low < Date.distantPast)
    r.record("futureLessThanHigh", Date.distantFuture < high)
    r.record("highLessThanHigh", high < high)
}
