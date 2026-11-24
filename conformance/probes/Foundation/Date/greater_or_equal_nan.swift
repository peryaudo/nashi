// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_greater_or_equal_nan(_ r: Recorder) {
    let undefined = Date(timeIntervalSinceReferenceDate: .nan)
    let date = Date(timeIntervalSinceReferenceDate: 0)
    r.record("nanGreaterOrEqualNumber", undefined >= date)
    r.record("numberGreaterOrEqualNaN", date >= undefined)
    r.record("nanGreaterOrEqualNaN", undefined >= undefined)
}
