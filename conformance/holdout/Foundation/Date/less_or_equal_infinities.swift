// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_less_or_equal_infinities(_ r: Recorder) {
    let low = Date(timeIntervalSinceReferenceDate: -.infinity)
    let high = Date(timeIntervalSinceReferenceDate: .infinity)
    r.record("lowLessOrEqualHigh", low <= high)
    r.record("highLessOrEqualHigh", high <= high)
    r.record("highLessOrEqualLow", high <= low)
    r.record("highLessOrEqualNaN", high <= Date(timeIntervalSinceReferenceDate: .nan))
}
