// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_less_adjacent_and_sorted(_ r: Recorder) {
    let value = 700000000.0
    r.record("lessThanNextUp", Date(timeIntervalSinceReferenceDate: value) < Date(timeIntervalSinceReferenceDate: value.nextUp))
    r.record("nextUpLessThanValue", Date(timeIntervalSinceReferenceDate: value.nextUp) < Date(timeIntervalSinceReferenceDate: value))
    let dates = [2.5, -1, 1e9, -1e9, 0].map { Date(timeIntervalSince1970: $0) }
    r.record("sorted", dates.sorted().map { $0.timeIntervalSince1970 })
    r.record("numberLessThanNaN", Date(timeIntervalSince1970: 0) < Date(timeIntervalSince1970: .nan))
}
