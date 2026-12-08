// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func lessOrEqual<T: Comparable>(_ left: T, _ right: T) -> Bool {
    left <= right
}

func probe_Foundation_Date_less_or_equal_nan_generic(_ r: Recorder) {
    let undefined = Date(timeIntervalSinceReferenceDate: .nan)
    let date = Date(timeIntervalSinceReferenceDate: 7)
    r.record("nanLessOrEqualNumber", lessOrEqual(undefined, date))
    r.record("numberLessOrEqualNaN", lessOrEqual(date, undefined))
    r.record("nanLessOrEqualNaN", lessOrEqual(undefined, undefined))
}
