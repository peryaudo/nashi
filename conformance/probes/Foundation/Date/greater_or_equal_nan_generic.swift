// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func greaterOrEqual<T: Comparable>(_ left: T, _ right: T) -> Bool {
    left >= right
}

func probe_Foundation_Date_greater_or_equal_nan_generic(_ r: Recorder) {
    let undefined = Date(timeIntervalSinceReferenceDate: .nan)
    let date = Date(timeIntervalSinceReferenceDate: -7)
    r.record("nanGreaterOrEqualNumber", greaterOrEqual(undefined, date))
    r.record("numberGreaterOrEqualNaN", greaterOrEqual(date, undefined))
    r.record("nanGreaterOrEqualNaN", greaterOrEqual(undefined, undefined))
}
