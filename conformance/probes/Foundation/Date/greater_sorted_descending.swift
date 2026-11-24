// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_greater_sorted_descending(_ r: Recorder) {
    let dates = [5.5, -3, 0, 978307200, -978307200, 0.25].map { Date(timeIntervalSinceReferenceDate: $0) }
    r.record("sorted", dates.sorted(by: >).map { $0.timeIntervalSinceReferenceDate })
}
