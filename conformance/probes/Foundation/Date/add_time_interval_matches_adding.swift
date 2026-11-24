// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_add_time_interval_matches_adding(_ r: Recorder) {
    let original = Date(timeIntervalSinceReferenceDate: 0.3)
    var date = original
    date.addTimeInterval(0.1)
    r.record("sameAsAdding", date == original.addingTimeInterval(0.1))
    r.record("isSum", date.timeIntervalSinceReferenceDate == 0.3 + 0.1)
}
