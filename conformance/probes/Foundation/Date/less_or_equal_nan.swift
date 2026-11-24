// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_less_or_equal_nan(_ r: Recorder) {
    let undefined = Date(timeIntervalSinceReferenceDate: .nan)
    let date = Date(timeIntervalSinceReferenceDate: 0)
    r.record("nanLessOrEqualNumber", undefined <= date)
    r.record("numberLessOrEqualNaN", date <= undefined)
    r.record("nanLessOrEqualNaN", undefined <= undefined)
}
