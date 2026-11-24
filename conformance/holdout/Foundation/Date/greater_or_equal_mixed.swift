// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_greater_or_equal_mixed(_ r: Recorder) {
    let low = Date(timeIntervalSinceReferenceDate: -.infinity)
    let date = Date(timeIntervalSince1970: 0)
    r.record("dateGreaterOrEqualLow", date >= low)
    r.record("lowGreaterOrEqualLow", low >= low)
    r.record("lowGreaterOrEqualDate", low >= date)
    r.record("nanGreaterOrEqualLow", Date(timeIntervalSince1970: .nan) >= low)
    r.record("zeroGreaterOrEqualNegativeZero", Date(timeIntervalSinceReferenceDate: 0.0) >= Date(timeIntervalSinceReferenceDate: -0.0))
}
