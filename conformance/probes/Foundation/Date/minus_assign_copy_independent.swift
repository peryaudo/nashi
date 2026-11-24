// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_minus_assign_copy_independent(_ r: Recorder) {
    var date = Date(timeIntervalSinceReferenceDate: 100)
    let copy = date
    date -= 11
    r.record("mutated", date.timeIntervalSinceReferenceDate)
    r.record("copy", copy.timeIntervalSinceReferenceDate)
}
