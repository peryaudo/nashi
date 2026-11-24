// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_equal_copy_and_nan_mixed(_ r: Recorder) {
    let date = Date(timeIntervalSince1970: 55.5)
    let copy = date
    r.record("copyEqual", copy == date)
    r.record("nanEqualsNumber", Date(timeIntervalSinceReferenceDate: .nan) == date)
    r.record("numberNotEqualNaN", date != Date(timeIntervalSinceReferenceDate: .nan))
    r.record("adjacentEqual", Date(timeIntervalSinceReferenceDate: 1.0) == Date(timeIntervalSinceReferenceDate: (1.0).nextUp))
    r.record("negativeInfinitiesEqual", Date(timeIntervalSinceReferenceDate: -.infinity) == Date(timeIntervalSinceReferenceDate: -.infinity))
}
