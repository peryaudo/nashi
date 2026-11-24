// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compare_matches_operators(_ r: Recorder) {
    let values = [-2.5, 0, 0.1, 0.1, 7]
    var agrees = true
    for a in values {
        for b in values {
            let left = Date(timeIntervalSinceReferenceDate: a)
            let right = Date(timeIntervalSinceReferenceDate: b)
            let expected: ComparisonResult = left < right ? .orderedAscending : (left > right ? .orderedDescending : .orderedSame)
            if left.compare(right) != expected { agrees = false }
        }
    }
    r.record("agrees", agrees)
}
