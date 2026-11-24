// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_greater_infinities(_ r: Recorder) {
    let low = Date(timeIntervalSinceReferenceDate: -.infinity)
    let high = Date(timeIntervalSinceReferenceDate: .infinity)
    r.record("highGreaterThanLow", high > low)
    r.record("highGreaterThanFuture", high > Date.distantFuture)
    r.record("lowGreaterThanLow", low > low)
    r.record("nanGreaterThanHigh", Date(timeIntervalSinceReferenceDate: .nan) > high)
    r.record("positiveZeroGreaterThanNegativeZero", Date(timeIntervalSinceReferenceDate: 0.0) > Date(timeIntervalSinceReferenceDate: -0.0))
}
