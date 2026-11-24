// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_greater_or_equal_equal_values(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 5.5)
    r.record("greaterOrEqualItself", date >= date)
    r.record("negativeZeroGreaterOrEqualZero", Date(timeIntervalSinceReferenceDate: -0.0) >= Date(timeIntervalSinceReferenceDate: 0.0))
}
