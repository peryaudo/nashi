// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_less_or_equal_equal_values(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 5.5)
    r.record("lessOrEqualItself", date <= date)
    r.record("negativeZeroLessOrEqualZero", Date(timeIntervalSinceReferenceDate: -0.0) <= Date(timeIntervalSinceReferenceDate: 0.0))
    r.record("zeroLessOrEqualNegativeZero", Date(timeIntervalSinceReferenceDate: 0.0) <= Date(timeIntervalSinceReferenceDate: -0.0))
}
